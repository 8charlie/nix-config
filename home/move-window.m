#import "space-move.h"
#import <dlfcn.h>

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc != 3) return 1;
        long long window = @(argv[1]).longLongValue;
        long long space = @(argv[2]).longLongValue;

        void *lib = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY);
        if (!lib) return 1;
        int (*connection)(void) = dlsym(lib, "SLSMainConnectionID");
        CFArrayRef (*spaces)(int, int, NSArray *) = dlsym(lib, "SLSCopySpacesForWindows");
        if (!connection || !spaces) return 1;

        int cid = connection();
        NSArray *windows = @[@(window)];
        NSArray *target = @[@(space)];
        if (!postMove(window, space)) return 1;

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
