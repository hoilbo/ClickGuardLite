#pragma once
#include <stdbool.h>
enum Decision { WaitForAccess, AttachOnce, CheckStatus };
static inline enum Decision decide(bool trusted, bool *attempted) {
    if (!trusted) { *attempted=false; return WaitForAccess; }
    if (*attempted) return CheckStatus;
    *attempted=true;
    return AttachOnce;
}
