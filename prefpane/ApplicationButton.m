//
//  ApplicationButton.m
//  Jitouch
//
//  Copyright 2021 Supasorn Suwajanakorn and Sukolsak Sakshuwong. All rights reserved.
//  Modified work Copyright 2022 Aaron Kollasch. All rights reserved.
//

#import "ApplicationButton.h"
#import "Settings.h"

@implementation ApplicationButton

- (NSString*)pathOfSelectedItem {
    return self.selectedItem.representedObject ?: @"";
}

- (void)addApplication:(NSString*)path {
    NSBundle *bundle = [NSBundle bundleWithPath: path];
    NSDictionary *infoDict = [bundle localizedInfoDictionary];
    NSString *displayName = [infoDict objectForKey: @"CFBundleDisplayName"];
    if (!displayName) {
        infoDict = [bundle infoDictionary];
        displayName = [infoDict objectForKey: @"CFBundleDisplayName"];
    }
    if (!displayName)
        displayName = [infoDict objectForKey: @"CFBundleName"];
    if (!displayName)
        displayName = [infoDict objectForKey: @"CFBundleExecutable"];

    if (displayName) { //TODO: workaround

        if ([displayName isEqualToString:@"RDC"])
            displayName = @"Remote Desktop Connection"; //TODO: workaround

        if (![allApps containsObject:displayName]) {
            [allApps addObject:displayName];
            [allAppPaths addObject:path];
        }
        for (NSMenuItem *existing in self.itemArray) {
            if ([existing.representedObject isEqual:path]) {
                [self selectItem:existing];
                return;
            }
        }
        NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:displayName action:nil keyEquivalent:@""];
        item.representedObject = path;
        item.image = [Settings iconForApplication:displayName path:path];
        {
            [[self menu] insertItem:item atIndex:[[[self menu] itemArray] count]-2];
            [self selectItemAtIndex:[[[self menu] itemArray] count]-3];
        }
        [item release];
    }
}

- (void)awakeFromNib {
    isPrefPane = YES;
    [Settings loadSettings:self];

    [self addItemWithTitle:@"All Applications"];
    [[self menu] addItem:[NSMenuItem separatorItem]];

    for (NSUInteger i = 0; i<[allApps count]; i++) {
        NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:[allApps objectAtIndex:i] action:nil keyEquivalent:@""];
        item.representedObject = [allAppPaths objectAtIndex:i];
        [[self menu] addItem:item];
        [item release];
    }

    [[self menu] addItem:[NSMenuItem separatorItem]];
    [self addItemWithTitle:@"Other..."];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(willOpenApplications:)
        name:NSPopUpButtonWillPopUpNotification object:self];
}

- (void)willOpenApplications:(NSNotification *)notification {
    for (NSMenuItem *item in self.itemArray) {
        if (item.representedObject && !item.image)
            item.image = [Settings iconForApplication:item.title path:item.representedObject];
    }
}

@end
