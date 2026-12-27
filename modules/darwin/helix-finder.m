// Opens files from Finder in Helix, in a new Ghostty window.
#import <AppKit/AppKit.h>

@interface Delegate : NSObject <NSApplicationDelegate>
@property BOOL opened;
@end

@implementation Delegate

- (void)openHelix:(NSArray<NSString *> *)files {
  self.opened = YES;

  // A Ghostty that is already running ignores --args, so start another (-n).
  // If it restored its old windows, it would not run the command.
  NSMutableArray<NSString *> *args = [@[
    @"-n", @"-b", @"com.mitchellh.ghostty", @"--args",
    @"--window-save-state=never"
  ] mutableCopy];
  if (files.count > 0) {
    NSString *dir = files[0].stringByDeletingLastPathComponent;
    [args addObject:[@"--working-directory=" stringByAppendingString:dir]];
  }
  // The login shell sets PATH, so Helix can find its language servers.
  [args addObjectsFromArray:@[ @"-e", @FISH, @"-lc", @"exec hx $argv" ]];
  [args addObjectsFromArray:files];

  NSTask *task = [NSTask new];
  task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/open"];
  task.arguments = args;
  NSError *error = nil;
  if ([task launchAndReturnError:&error]) {
    [task waitUntilExit];
  } else {
    NSLog(@"could not start Ghostty: %@", error);
  }
}

- (void)application:(NSApplication *)app openFiles:(NSArray<NSString *> *)files {
  [self openHelix:files];
  [app replyToOpenOrPrint:NSApplicationDelegateReplySuccess];
}

// Runs after openFiles, or alone when the app is started without a file.
- (void)applicationDidFinishLaunching:(NSNotification *)notification {
  if (!self.opened) {
    [self openHelix:@[]];
  }
  [NSApp terminate:nil];
}

@end

int main(void) {
  @autoreleasepool {
    Delegate *delegate = [Delegate new];
    NSApplication.sharedApplication.delegate = delegate;
    [NSApp run];
  }
  return 0;
}
