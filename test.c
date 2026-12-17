#include <assert.h>
#include "Filter.h"
#include "Access.h"
int main(void) {
    bool started=false;
    assert(decide(false,&started)==WaitForAccess);
    assert(decide(false,&started)==WaitForAccess);
    assert(decide(true,&started)==AttachOnce);
    assert(decide(true,&started)==CheckStatus);
    assert(decide(false,&started)==WaitForAccess);
    assert(decide(true,&started)==AttachOnce);
    Guard g={0};
    assert(!filterMouse(&g,0,Press,1));
    keyEvent(&g,2,.5);
    assert(!filterMouse(&g,0,Drag,2.1));
    assert(!filterMouse(&g,0,Release,2.2));
    assert(filterMouse(&g,1,Press,2.25));
    keyEvent(&g,2.375,.5);
    assert(filterMouse(&g,0,Press,2.75));
    assert(filterMouse(&g,1,Drag,3));
    assert(filterMouse(&g,0,Release,3));
    assert(filterMouse(&g,1,Release,3));
    assert(!filterMouse(&g,0,Press,3.1));
    assert(g.keys==2 && g.clicks==4 && g.blocked==2);
    keyEvent(&g,10,.5);
    assert(!protectedNow(&g,10.5));
    assert(protectedNow(&g,10.499));
    for(int ms=150; ms<=1000; ms+=50) {
        keyEvent(&g,11,ms/1000.);
        assert(protectedNow(&g,11+(ms-1)/1000.));
        assert(!protectedNow(&g,11+(ms+1)/1000.));
    }
}
