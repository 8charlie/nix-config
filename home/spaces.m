#import "space-move.h"
#include <lauxlib.h>

// Private CoreGraphics fields for a horizontal Dock swipe on macOS 26.
enum {
    eventType = 55, gestureKind = 110, motion = 123, progress = 124,
    velocityX = 129, velocityY = 130, phase = 132,
};

static bool postSwipes(lua_Integer distance) {
    // Later Dock versions use a different event format. Let PaperWM take over.
    if (NSProcessInfo.processInfo.operatingSystemVersion.majorVersion != 26) return false;
    if (distance == 0 || distance < -16 || distance > 16) return false;

    // The sign chooses the direction. A single unit of 16.16 progress leaves
    // almost nothing to animate, while velocity commits the gesture.
    const double travel = (distance < 0 ? -1.0 : 1.0) / 65536.0;
    const double speed = 2000.0 * distance;
    const int steps = (int)llabs(distance);
    for (int step = 0; step < steps; step++) {
        const int phases[] = {1, 2, 4}; // began, changed, ended
        for (int i = 0; i < 3; i++) {
            CGEventRef event = CGEventCreate(NULL);
            if (!event) return false;
            CGEventSetIntegerValueField(event, eventType, 30); // Dock control
            CGEventSetIntegerValueField(event, gestureKind, 23); // Dock swipe
            CGEventSetIntegerValueField(event, motion, 1); // horizontal
            CGEventSetIntegerValueField(event, phase, phases[i]);
            CGEventSetDoubleValueField(event, progress, travel);
            CGEventSetDoubleValueField(event, velocityX, speed);
            CGEventSetDoubleValueField(event, velocityY, speed);
            CGEventPost(kCGSessionEventTap, event);
            CFRelease(event);
        }
    }
    return true;
}

static int swipe(lua_State *L) {
    lua_pushboolean(L, postSwipes(luaL_checkinteger(L, 1)));
    return 1;
}

static int moveWindow(lua_State *L) {
    lua_Integer window = luaL_checkinteger(L, 1);
    lua_Integer space = luaL_checkinteger(L, 2);
    lua_pushboolean(L, postMove(window, space));
    return 1;
}

int luaopen_spaces(lua_State *L) {
    const luaL_Reg functions[] = {
        {"swipe", swipe}, {"move", moveWindow}, {NULL, NULL}
    };
    luaL_newlib(L, functions);
    return 1;
}
