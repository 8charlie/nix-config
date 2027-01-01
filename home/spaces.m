#import "space-move.h"
#include <lauxlib.h>
#include "include/ISS.h"

// Hammerspoon handles the hotkeys and checks the live Space after each swipe.
// No need for ISS's event tap or its predicted Space index.
static int switchSpace(lua_State *L) {
    lua_Integer index = luaL_checkinteger(L, 1);
    lua_pushboolean(L, index > 0 && index <= UINT_MAX && iss_switch_to_index(index - 1));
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
        {"switch", switchSpace}, {"move", moveWindow}, {NULL, NULL}
    };
    luaL_newlib(L, functions);
    return 1;
}
