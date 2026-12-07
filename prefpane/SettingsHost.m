#import <Cocoa/Cocoa.h>
#import <PreferencePanes/PreferencePanes.h>

@interface JitouchSettingsHost : NSObject <NSApplicationDelegate>
@property(nonatomic, strong) NSWindow *window;
@property(nonatomic, strong) NSPreferencePane *pane;
@end

@implementation JitouchSettingsHost

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    NSURL *url = [NSBundle.mainBundle.builtInPlugInsURL
        URLByAppendingPathComponent:@"Jitouch.prefPane" isDirectory:YES];
    NSBundle *bundle = url ? [NSBundle bundleWithURL:url] : nil;
    Class paneClass = bundle.principalClass;
    if ([paneClass isSubclassOfClass:NSPreferencePane.class])
        self.pane = [[paneClass alloc] initWithBundle:bundle];

    NSString *title = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleDisplayName"] ?: @"Jitouch Settings";
    NSView *content = [self.pane loadMainView];
    if (!content) {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = [NSString stringWithFormat:@"%@ could not be loaded.", title];
        [NSApp activateIgnoringOtherApps:YES];
        [alert runModal];
        [NSApp terminate:nil];
        return;
    }

    // Show the nib's own window when available so its content and sheet owners stay together.
    self.window = content.window;
    if (!self.window) {
        self.window = [[NSWindow alloc]
            initWithContentRect:(NSRect){NSZeroPoint, content.frame.size}
            styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable
            backing:NSBackingStoreBuffered defer:NO];
        self.window.contentView = content;
    }
    self.window.releasedWhenClosed = NO;
    self.window.title = title;
    self.window.delegate = (id<NSWindowDelegate>)self.pane;
    [self.pane willSelect];
    [self.window center];
    [self.window makeKeyAndOrderFront:nil];
    [self.pane didSelect];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)hasVisibleWindows {
    if (self.window.miniaturized)
        [self.window deminiaturize:nil];
    [self.window makeKeyAndOrderFront:nil];
    return YES;
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [self.pane willUnselect];
    [self.pane didUnselect];
}

@end

int main(void) {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        __attribute__((objc_precise_lifetime)) JitouchSettingsHost *host = [[JitouchSettingsHost alloc] init];
        app.delegate = host;
        [app run];
    }
    return 0;
}
