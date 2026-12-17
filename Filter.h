#pragma once
#include <stdbool.h>
typedef struct {
    double until;
    unsigned long keys, clicks, blocked;
    bool swallow[2];
} Guard;
enum Phase { Press, Drag, Release };
static inline void keyEvent(Guard *g, double now, double duration) {
    g->keys++;
    g->until=now+duration;
}
static inline bool protectedNow(const Guard *g, double now) {
    return now<g->until;
}
static inline bool filterMouse(Guard *g, int button, enum Phase phase, double now) {
    if (phase==Press) {
        g->clicks++;
        g->swallow[button]=protectedNow(g,now);
        if(g->swallow[button]) g->blocked++;
    }
    bool drop=g->swallow[button];
    if(phase==Release) g->swallow[button]=false;
    return drop;
}
