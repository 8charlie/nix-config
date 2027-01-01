#import <AppKit/AppKit.h>

// SkyLight's bridged move works across applications on macOS 26.4+.
@interface NSObject (SpaceMove)
- (instancetype)initWithWindows:(NSArray<NSNumber *> *)windows spaceID:(uint64_t)space;
- (void)performWithWMBridgeDelegate;
@end

// Posting is asynchronous. The caller checks which Space the window lands on.
static BOOL postMove(long long window, long long space) {
    if (window <= 0 || window > UINT32_MAX || space <= 0) return NO;
    @try {
        Class move = NSClassFromString(@"SLSBridgedMoveWindowsToManagedSpaceOperation");
        if (![move instancesRespondToSelector:@selector(initWithWindows:spaceID:)] ||
            ![move instancesRespondToSelector:@selector(performWithWMBridgeDelegate)]) return NO;

        id operation = [[move alloc] initWithWindows:@[@(window)] spaceID:space];
        [operation performWithWMBridgeDelegate];
        return operation != nil;
    } @catch (NSException *exception) {
        NSLog(@"Space move failed: %@", exception.reason);
        return NO;
    }
}
