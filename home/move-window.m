#import <Foundation/Foundation.h>
#import <dlfcn.h>

// SkyLight's bridged move works across applications on macOS 26.4+.
// Resolve it at runtime so PaperWM can fall back if the interface changes.
@interface NSObject (SpaceMove)
- (instancetype)initWithWindows:(NSArray<NSNumber *> *)windows spaceID:(uint64_t)space;
- (void)performWithWMBridgeDelegate;
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc != 3) return 1;
        long long window = @(argv[1]).longLongValue;
        long long space = @(argv[2]).longLongValue;
        if (window <= 0 || window > UINT32_MAX || space <= 0) return 1;

        void *lib = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY);
        if (!lib) return 1;
        int (*connection)(void) = dlsym(lib, "SLSMainConnectionID");
        CFArrayRef (*spaces)(int, int, NSArray *) = dlsym(lib, "SLSCopySpacesForWindows");
        Class move = NSClassFromString(@"SLSBridgedMoveWindowsToManagedSpaceOperation");
        if (!connection || !spaces ||
            ![move instancesRespondToSelector:@selector(initWithWindows:spaceID:)] ||
            ![move instancesRespondToSelector:@selector(performWithWMBridgeDelegate)]) return 1;

        int cid = connection();
        NSArray *windows = @[@(window)];
        NSArray *target = @[@(space)];
        id operation = [[move alloc] initWithWindows:windows spaceID:space];
        [operation performWithWMBridgeDelegate];

        // The request is asynchronous. Keep the helper alive until WindowServer
        // confirms the move, so focusing the window won't switch us back.
        NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow:0.4];
        do {
            NSArray *actual = CFBridgingRelease(spaces(cid, 7, windows));
            if ([actual isEqualToArray:target]) return 0;
            [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.002]];
        } while (deadline.timeIntervalSinceNow > 0);
        return 1;
    }
}
