//
//  JitouchAppDelegate.m
//  Jitouch
//
//  Copyright 2021 Supasorn Suwajanakorn and Sukolsak Sakshuwong. All rights reserved.
//  Modified work Copyright 2021 Aaron Kollasch. All rights reserved.
//

#import "JitouchAppDelegate.h"
#import "Settings.h"
#import "Gesture.h"
#import <Carbon/Carbon.h>
#import <CoreFoundation/CFPreferences.h>
#import "SystemPreferences.h"

CGKeyCode keyMap[128]; // for dvorak support

static BOOL isStandaloneBuild(void) {
    return [[[NSBundle mainBundle] bundleIdentifier] isEqualToString:@"com.jitouch.Jitouch.ClassicTest"];
}

static NSString *appDisplayName(void) {
    return [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"] ?: @"Jitouch";
}

@implementation JitouchAppDelegate

@synthesize window;

- (void)unloadJitouchLaunchAgent {
    NSString *plistPath = [@"~/Library/LaunchAgents/com.jitouch.Jitouch.plist" stringByStandardizingPath];
    NSArray *unloadArgs = [NSArray arrayWithObjects:@"unload",
                           plistPath,
                           nil];
    NSTask *unloadTask = [NSTask launchedTaskWithLaunchPath:@"/bin/launchctl" arguments:unloadArgs];
    [unloadTask waitUntilExit];
}

#pragma mark - Menu

- (BOOL)validateMenuItem:(NSMenuItem *)item {
    return YES;
}

- (void)showIcon {
    theMenu = [[[NSMenu alloc] initWithTitle:@"Contextual Menu"] autorelease];
    [theMenu addItemWithTitle:[NSString stringWithFormat:@"Turn %@ Off", appDisplayName()] action:@selector(switchChange:) keyEquivalent:@""];
    [theMenu addItemWithTitle:@"Open Preferences..." action:@selector(preferences:) keyEquivalent:@""];
    if (isStandaloneBuild()) {
        for (NSString *key in @[@"Show Window Gesture Icon", @"Show Character Strokes"]) {
            NSMenuItem *item = [theMenu addItemWithTitle:key action:@selector(toggleGestureFeedback:) keyEquivalent:@""];
            item.state = [[NSUserDefaults standardUserDefaults] boolForKey:key] ? NSControlStateValueOn : NSControlStateValueOff;
        }
        [theMenu addItemWithTitle:@"Check Permissions…" action:@selector(showPermissionStatus:) keyEquivalent:@""];
    }
    [theMenu addItem:[NSMenuItem separatorItem]];
    [theMenu addItemWithTitle:[NSString stringWithFormat:@"Quit %@", appDisplayName()] action:@selector(quit:) keyEquivalent:@""];

    NSStatusBar *bar = [NSStatusBar systemStatusBar];
    theItem = [bar statusItemWithLength:NSVariableStatusItemLength];
    [theItem retain];
    [self updateIconImage];
    [theItem setHighlightMode:YES];
    [theItem setMenu:theMenu];
}

- (void)hideIcon {
    [[NSStatusBar systemStatusBar] removeStatusItem:theItem];
    [theItem release];
    theItem = nil;
}

- (void)updateIconImage {
    if (enAll) {
        NSImage *img = [NSImage imageNamed:@"logosmall"];
        [img setTemplate:YES];
        [theItem setImage:img];
    } else {
        NSImage *img = [NSImage imageNamed:@"logosmalloff"];
        [img setTemplate:YES];
        [theItem setImage:img];
    }
}

- (void)preferences:(id)sender  {
    if (isStandaloneBuild()) {
        NSURL *url = [[[NSBundle mainBundle] bundleURL]
            URLByAppendingPathComponent:@"Contents/Helpers/Jitouch Settings.app" isDirectory:YES];
        if ([[NSFileManager defaultManager] fileExistsAtPath:url.path]) {
            NSWorkspaceOpenConfiguration *configuration = [NSWorkspaceOpenConfiguration configuration];
            [[NSWorkspace sharedWorkspace] openApplicationAtURL:url configuration:configuration
                completionHandler:^(NSRunningApplication *application, NSError *error) {
                    if (error) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [NSApp activateIgnoringOtherApps:YES];
                            [NSApp presentError:error];
                        });
                    }
                }];
            return;
        }
    }
    NSString *prefPath = [@"~/Library/PreferencePanes/Jitouch.prefPane" stringByExpandingTildeInPath];
    if (![[NSFileManager defaultManager] fileExistsAtPath:prefPath]) {
        prefPath = @"/Library/PreferencePanes/Jitouch.prefPane";
    }

    if ([[NSFileManager defaultManager] fileExistsAtPath:prefPath]) {
        [[NSWorkspace sharedWorkspace] openFile:prefPath];
    } else {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Can't find the jitouch preference panel."];
        [alert setInformativeText:@"Please reinstall jitouch."];
        [alert setAlertStyle:NSAlertStyleWarning];
        [NSApp activateIgnoringOtherApps:YES];
        [alert runModal];
        [alert release];
    }
}


- (void)quit:(id)sender {
    if ([[[NSBundle mainBundle] bundleIdentifier] isEqualToString:(NSString *)appID])
        [self unloadJitouchLaunchAgent];

    // Quit
    [NSApp terminate: sender];
}

- (void)refreshMenu {
    BOOL showMenu = isStandaloneBuild() || [[settings objectForKey:@"ShowIcon"] boolValue];
    if (theItem == nil && showMenu) {
        [self showIcon];
    } else if (theItem != nil && !showMenu) {
        [self hideIcon];
    }
    if (theItem) {
        if (enAll) {
            [[theMenu itemAtIndex:0] setTitle:[NSString stringWithFormat:@"Turn %@ Off", appDisplayName()]];
        } else {
            [[theMenu itemAtIndex:0] setTitle:[NSString stringWithFormat:@"Turn %@ On", appDisplayName()]];
        }
        [self updateIconImage];
    }
}

- (void)switchChange:(id)sender {
    enAll = !enAll;
    [self refreshMenu];
    [self saveSettings];

    if (!enAll)
        turnOffGestures();
}

- (void)showPermissionStatus:(id)sender {
    BOOL accessibility = AXIsProcessTrusted();
    BOOL inputMonitoring = CGPreflightListenEventAccess();
    NSAlert *alert = [[[NSAlert alloc] init] autorelease];
    alert.messageText = @"Jitouch Permissions";
    alert.informativeText = [NSString stringWithFormat:
        @"Build %@\nAccessibility — %@\nInput Monitoring — %@\n\n"
         "If gestures do not work, check System Settings › Privacy & Security for this copy of Jitouch.",
        [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleVersion"],
        accessibility ? @"Allowed" : @"Not allowed",
        inputMonitoring ? @"Allowed" : @"Not allowed"];
    [NSApp activateIgnoringOtherApps:YES];
    [alert runModal];
}

- (void)toggleGestureFeedback:(NSMenuItem *)item {
    BOOL enabled = item.state != NSControlStateValueOn;
    [[NSUserDefaults standardUserDefaults] setBool:enabled forKey:item.title];
    item.state = enabled ? NSControlStateValueOn : NSControlStateValueOff;
    if ([item.title isEqualToString:@"Show Window Gesture Icon"])
        setWindowMotionIconEnabled(enabled);
    else
        setCharacterStrokeFeedbackEnabled(enabled);
}

#pragma mark - Settings

- (void)saveSettings {
    [Settings setKey:@"enAll" withInt:enAll];
    [Settings noteSettingsUpdated2];
}

- (void)settingsUpdated:(NSNotification *)aNotification {
    //[Settings loadSettings];

    [Settings loadSettings2:aNotification.userInfo]; // fixes bug in mountain lion
    [self refreshMenu];

    if (!enAll)
        turnOffGestures();
}

#pragma mark - Initialization


- (void)checkAXAPI {
    AXIsProcessTrustedWithOptions((CFDictionaryRef)@{(id)kAXTrustedCheckOptionPrompt: @(YES)});
}

/*
void languageChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    for (int i = 0; i < 128; i++)
        keyMap[i] = (CGKeyCode)i;
    NSString *inputSource = (NSString*)TISGetInputSourceProperty(TISCopyCurrentKeyboardInputSource(), kTISPropertyLocalizedName);
    if ([inputSource isEqualToString:@"Dvorak"] || [inputSource isEqualToString:@"Svorak"]) {
        keyMap[13] = 43; //w -> ,
        keyMap[12] = 7;  //q -> x
        keyMap[17] = 40; //t -> k
        keyMap[4] = 38;  //h -> j
        keyMap[15] = 31; //r -> o
        keyMap[45] = 37; //n -> l
        keyMap[8] = 34; //c -> i
        keyMap[9] = 47; //v -> >
        keyMap[31] = 1; //o ->
        keyMap[37] = 45; //l -> n
        keyMap[3] = 32; // f -> u
        keyMap[40] = 17;
    } else if ([inputSource isEqualToString:@"French"]) {
        keyMap[13] = 6;  //w -> z
        keyMap[12] = 0;  //q -> a
    }
}
*/

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    [Settings loadSettings];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults registerDefaults:@{@"Show Window Gesture Icon": @YES, @"Show Character Strokes": @YES}];

    [self refreshMenu];

    // Move this task to prefpane instead. Starting at Sierra
    //[self addJitouchToLoginItems];

    //languageChanged(NULL, NULL, NULL, NULL, NULL);

    [self checkAXAPI];
    gesture = [[Gesture alloc] init];
    setWindowMotionIconEnabled([defaults boolForKey:@"Show Window Gesture Icon"]);
    setCharacterStrokeFeedbackEnabled([defaults boolForKey:@"Show Character Strokes"]);

    [[NSDistributedNotificationCenter defaultCenter] addObserver: self
                                                        selector: @selector(settingsUpdated:)
                                                            name: @"My Notification"
                                                          object: isStandaloneBuild() ? @"com.jitouch.Jitouch.ClassicTest.Settings" : @"com.jitouch.Jitouch.PrefpaneTarget"];

    [[[NSWorkspace sharedWorkspace] notificationCenter] addObserver:self selector:@selector(wokeUp:) name:NSWorkspaceDidWakeNotification object: NULL];

    //CFNotificationCenterAddObserver(CFNotificationCenterGetDistributedCenter(), self, languageChanged, kTISNotifySelectedKeyboardInputSourceChanged, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
}

- (void)wokeUp:(NSNotification *)aNotification {
    NSLog(@"Woke up.");
    [self reload];
}

- (void)reload {
    [gesture reload];
}

@end
