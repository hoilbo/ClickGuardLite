#import <Cocoa/Cocoa.h>
#import <ApplicationServices/ApplicationServices.h>
#include "Filter.h"
#include <time.h>
static Guard g;
static double delaySec=.5;
static CFMachPortRef keys,mouse;
static double clockNow(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC,&t);
    return (double)t.tv_sec + t.tv_nsec*1e-9;
}
static CGEventRef receive(CGEventTapProxy proxy,CGEventType type,CGEventRef e,void *ctx) {
    if(type==kCGEventTapDisabledByTimeout || type==kCGEventTapDisabledByUserInput) {
        CFMachPortRef port=*(CFMachPortRef *)ctx;
        if(port==mouse) g.swallow[0]=g.swallow[1]=false;
        if(port && type==kCGEventTapDisabledByTimeout) CGEventTapEnable(port,true);
        return e;
    }
    int b;
    enum Phase phase;
    switch(type) {
        case kCGEventKeyDown: case kCGEventKeyUp:
            keyEvent(&g,clockNow(),delaySec);
            return e;
        case kCGEventLeftMouseDown: b=0; phase=Press; break;
        case kCGEventRightMouseDown: b=1; phase=Press; break;
        case kCGEventLeftMouseUp: b=0; phase=Release; break;
        case kCGEventRightMouseUp: b=1; phase=Release; break;
        case kCGEventLeftMouseDragged: b=0; phase=Drag; break;
        case kCGEventRightMouseDragged: b=1; phase=Drag; break;
        default: return e;
    }
    if(!filterMouse(&g,b,phase,clockNow())) return e;
    if(phase==Drag) {CGEventSetType(e,kCGEventMouseMoved); return e;}
    return NULL;
}
static void attach(CFMachPortRef *port,CGEventMask mask,CGEventTapOptions mode) {
    *port=CGEventTapCreate(kCGSessionEventTap,kCGHeadInsertEventTap,mode,mask,receive,port);
    if(!*port) return;
    CFRunLoopSourceRef src=CFMachPortCreateRunLoopSource(NULL,*port,0);
    if(!src) {CFMachPortInvalidate(*port); CFRelease(*port); *port=NULL; return;}
    CFRunLoopAddSource(CFRunLoopGetMain(),src,kCFRunLoopCommonModes);
    CFRelease(src);
    CGEventTapEnable(*port,true);
}
static bool enabled(CFMachPortRef p) {
    return p && CFMachPortIsValid(p) && CGEventTapIsEnabled(p);
}
#include "Access.h"
static bool attempted;
static void detach(CFMachPortRef *p) {
    if (*p) {CFMachPortInvalidate(*p); CFRelease(*p); *p=NULL;}
}
@interface GuardDelegate : NSObject <NSApplicationDelegate>
@property(strong) NSStatusItem *item;
@property(strong) NSMenuItem *status;
@property(strong) NSMenuItem *repair;
@property(copy) NSString *lastState;
@end
@implementation GuardDelegate
- (void)repairAccess:(id)sender {
    if (!AXIsProcessTrusted()) {
        NSDictionary *opts=@{(__bridge NSString *)kAXTrustedCheckOptionPrompt:@YES};
        AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)opts);
        [[NSWorkspace sharedWorkspace] selectFile:NSBundle.mainBundle.bundlePath inFileViewerRootedAtPath:@""];
    }
    attempted=false;
    [self refresh:nil];
}
- (void)refresh:(NSTimer *)timer {
    BOOL trusted=AXIsProcessTrusted();
    enum Decision action=decide(trusted,&attempted);
    if(action!=CheckStatus && (keys || mouse)) {
        detach(&keys); detach(&mouse); g=(Guard){0};
    }
    if(action==AttachOnce) {
    attach(&mouse,CGEventMaskBit(kCGEventLeftMouseDown)|CGEventMaskBit(kCGEventRightMouseDown)|
        CGEventMaskBit(kCGEventLeftMouseUp)|CGEventMaskBit(kCGEventRightMouseUp)|
        CGEventMaskBit(kCGEventLeftMouseDragged)|CGEventMaskBit(kCGEventRightMouseDragged),kCGEventTapOptionDefault);
    attach(&keys,CGEventMaskBit(kCGEventKeyDown)|CGEventMaskBit(kCGEventKeyUp),kCGEventTapOptionListenOnly);
    }
    BOOL k=enabled(keys), m=enabled(mouse);
    self.repair.hidden=k && m;
    self.repair.title=trusted ? @"重新检测" : @"申请权限并定位应用";
    NSString *state=!trusted ? @"等待辅助功能授权" : k && m ? @"防误触已启用" : !k && !m ? @"监听未启动" : !k ? @"键盘监听未启用" : @"点击过滤未启用";
    if([state isEqualToString:self.lastState]) return;
    self.lastState=state;
    self.status.title=state;
    self.item.button.toolTip=state;
    NSImage *icon=nil;
    if (@available(macOS 11.0,*)) {
        icon=[NSImage imageWithSystemSymbolName:(k && m ? @"checkmark.shield.fill" : @"exclamationmark.triangle.fill") accessibilityDescription:state];
        icon.template=YES;
    }
    self.item.button.image=icon;
    self.item.button.title=icon ? @"" : (k && m ? @"✓" : @"⚠");
    self.item.button.imagePosition=icon ? NSImageOnly : NSNoImage;
}
- (void)choose:(NSMenuItem *)sender {
    delaySec=sender.tag/1000.;
    [[NSUserDefaults standardUserDefaults] setInteger:sender.tag forKey:@"DelayMS"];
    for(NSMenuItem *i in sender.menu.itemArray)
        if(i.tag>0) i.state=i==sender? NSControlStateValueOn:NSControlStateValueOff;
}
- (void)applicationDidFinishLaunching:(NSNotification *)note {
    self.item=[[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
    NSMenu *menu=[NSMenu new];
    menu.autoenablesItems=NO;
    self.status=[menu addItemWithTitle:@"正在启动" action:NULL keyEquivalent:@""];
    self.status.enabled=NO;
    self.repair=[menu addItemWithTitle:@"重新检测" action:@selector(repairAccess:) keyEquivalent:@""];
    self.repair.target=self;
    [menu addItem:[NSMenuItem separatorItem]];
    NSMenuItem *options=[menu addItemWithTitle:@"防误触时长" action:NULL keyEquivalent:@""];
    NSMenu *durations=[[NSMenu alloc] initWithTitle:@"防误触时长"];
    options.submenu=durations;
    NSInteger ms=[[NSUserDefaults standardUserDefaults] integerForKey:@"DelayMS"];
    NSMenuItem *selected=nil,*fallback=nil;
    NSArray *labels=@[@"最短",@"较短",@"适中",@"稍长",@"较长",@"最长"];
    NSUInteger index=0;
    for(NSNumber *n in @[@150,@200,@300,@400,@500,@1000]) {
        NSMenuItem *i=[durations addItemWithTitle:labels[index++] action:@selector(choose:) keyEquivalent:@""];
        i.tag=n.integerValue; i.target=self;
        if(i.tag==ms) selected=i;
        if(i.tag==500) fallback=i;
    }
    [menu addItemWithTitle:@"关闭并退出" action:@selector(terminate:) keyEquivalent:@""].target=NSApp;
    self.item.menu=menu;
    [self choose:selected ?: fallback];
    self.item.button.title=@"…";
    NSUserDefaults *prefs=[NSUserDefaults standardUserDefaults];
    if(!AXIsProcessTrusted() && ![prefs boolForKey:@"DidRequestAccess"]) {
        [prefs setBool:YES forKey:@"DidRequestAccess"];
        NSDictionary *opts=@{(__bridge NSString *)kAXTrustedCheckOptionPrompt:@YES};
        AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)opts);
    }
    [self refresh:nil];
    NSTimer *timer=[NSTimer timerWithTimeInterval:1.0 target:self selector:@selector(refresh:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:timer forMode:NSRunLoopCommonModes];
}
@end
int main(void) {
    @autoreleasepool {
        NSApplication *app=[NSApplication sharedApplication];
        GuardDelegate * __attribute__((objc_precise_lifetime)) delegate=[GuardDelegate new];
        app.delegate=delegate;
        [app run];
    }
    return 0;
}
