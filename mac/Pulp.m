#import <sys/resource.h>
#import <QuartzCore/QuartzCore.h>
#import "Glass.m"
#import <AVFoundation/AVFoundation.h>
#import <Carbon/Carbon.h>
#import <time.h>

static NSString *const defaultStation=@"https://lofi-beats.stream.laut.fm/lofi-beats";
static int64_t clockMS(void){return clock_gettime_nsec_np(CLOCK_MONOTONIC)/1000000;}
static NSUserDefaults *prefs(void){return NSUserDefaults.standardUserDefaults;}
static NSString *digits(int64_t n){
    return n>=3600?[NSString stringWithFormat:@"%lld:%02lld:%02lld",n/3600,n/60%60,n%60]:
                   [NSString stringWithFormat:@"%02lld:%02lld",n/60,n%60];
}
@interface Vessel:NSPanel @end
@implementation Vessel
-(BOOL)canBecomeKeyWindow{return YES;}
@end
#import "Guide.h"

@interface Pulp:NSView<NSApplicationDelegate,NSTextFieldDelegate,NSMenuDelegate>{
    pulp_Session state;
    NSBitmapImageRep *frame;
    Vessel *panel;
    NSTextField *entry;
    NSStatusItem *status;
    NSTimer *timer,*invitation;
    double liftedAt,lift;
    NSMenu *options;
    NSWindow *veil;
    AVAudioPlayer *cuePlayer,*noise,*noisePreview;
    NSInteger playingSource;
    BOOL dragging,nearControl;
    NSPoint dragOrigin,dragScreen;
    double lastTurn,detent,scrollRemainder;
    double holdSince,pressure,springStart,springOffset;
    BOOL gestureHeld;
    NSTimer *settle;
    AVPlayer *radio;
    double strain;
    NSPoint start,lastPoint;
    NSPanel *guidePanel;
    int64_t initial,lastTick,shown,lastClick;
    double distance,lastMotion,lastScroll,previousAngle;
    BOOL loose,circular,spinning,fine,moving,editing,hover,stem,hidden;
    EventHotKeyRef hotKey;
}
@end
static OSStatus reveal(EventHandlerCallRef next,EventRef e,void *ctx){
    [(__bridge Pulp *)ctx performSelectorOnMainThread:@selector(frost:) withObject:nil waitUntilDone:NO];
    return noErr;
}
@implementation Pulp
-(BOOL)isFlipped{return YES;}
-(BOOL)acceptsFirstResponder{return YES;}
-(BOOL)acceptsFirstMouse:(NSEvent *)event{return YES;}
-(void)applicationDidFinishLaunching:(NSNotification *)note{
    [prefs() registerDefaults:@{@"focusSeconds":@1500,@"shortSeconds":@300,@"longSeconds":@900,@"frequency":@4,@"source":@1,@"cueVolume":@.58,@"volume":@0.42,@"haptic":@YES}];
    panel=[[Vessel alloc]initWithContentRect:self.bounds styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
    panel.opaque=NO;panel.backgroundColor=NSColor.clearColor;panel.hasShadow=NO;
    panel.hidesOnDeactivate=NO;panel.contentView=self;
    panel.collectionBehavior=NSWindowCollectionBehaviorFullScreenAuxiliary|NSWindowCollectionBehaviorMoveToActiveSpace;
    NSRect screen=NSScreen.mainScreen.visibleFrame;
    [panel setFrameOrigin:NSMakePoint(NSMaxX(screen)-self.bounds.size.width-24,NSMaxY(screen)-self.bounds.size.height-22)];
    [panel setFrameAutosaveName:@"PulpPosition"];
    [panel setFrame:[panel constrainFrameRect:panel.frame toScreen:panel.screen] display:NO];
    panel.acceptsMouseMovedEvents=YES;
    [self addTrackingArea:[[NSTrackingArea alloc]initWithRect:self.bounds options:NSTrackingMouseMoved|NSTrackingMouseEnteredAndExited|NSTrackingActiveAlways owner:self userInfo:nil]];

    [self addToolTipRect:NSMakeRect(0,0,46,46) owner:@"Toggle focus audio" userData:NULL];
    [self addToolTipRect:NSMakeRect(204,0,46,46) owner:@"Toggle frost" userData:NULL];
    [self addToolTipRect:NSMakeRect(15,85,220,85) owner:@"Drag to move · Sweep to stir · Right-click for options" userData:NULL];
    [self addToolTipRect:NSMakeRect(40,181,170,37) owner:@"Drag or scroll to set minutes · Shift for seconds" userData:NULL];
    [self addToolTipRect:NSMakeRect(53,227,144,43) owner:@"Click to type minutes or m:ss" userData:NULL];
    status=[NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    status.button.image=[NSImage imageWithSystemSymbolName:@"timer" accessibilityDescription:@"Pulp"];
    status.button.imagePosition=NSImageLeading;
    options=[NSMenu new];options.delegate=self;status.menu=options;
    [self updateLevel];
    [self loadSchedule];
    [self change:1 value:state.focus];
    state.angle=state.duration/60.0;frame=nil;
    [panel makeKeyAndOrderFront:nil];[panel makeFirstResponder:self];
    [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self selector:@selector(wake:) name:NSWorkspaceDidWakeNotification object:nil];
    [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self selector:@selector(spaceChanged:) name:NSWorkspaceActiveSpaceDidChangeNotification object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(visibility:) name:NSWindowDidChangeOcclusionStateNotification object:panel];
    InstallApplicationEventHandler(reveal,1,(&(EventTypeSpec){kEventClassKeyboard,kEventHotKeyPressed}),(__bridge void *)self,NULL);
#ifndef SMOKE
    if(![prefs() boolForKey:@"guideSeen2"])[self guide:nil];
#endif
#ifdef SMOKE
    [self performSelector:getenv("PULP_CAPTURE")?@selector(captureSession):@selector(smoke) withObject:nil afterDelay:.15];
#else
    RegisterEventHotKey(kVK_ANSI_F,controlKey|optionKey,(EventHotKeyID){'Pulp',1},GetApplicationEventTarget(),0,&hotKey);
#endif
}
-(void)visibility:(NSNotification *)n{
    hidden=!(panel.occlusionState & NSWindowOcclusionStateVisible);
    if(!hidden){ frame=nil; [self change:0 value:0]; }
}
-(void)wake:(NSNotification *)n{[self change:0 value:0];}
-(void)spaceChanged:(NSNotification *)n{if(veil)[self frost:nil];}
-(void)updateLevel{panel.level=([prefs() boolForKey:@"pin"]||veil)?NSFloatingWindowLevel:NSNormalWindowLevel;}
#import "Focus.inc"
-(void)invite{
    if(state.duration<=60||state.phase!=0||NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion)return;
    liftedAt=CACurrentMediaTime();
    if(invitation)return;
    invitation=[NSTimer timerWithTimeInterval:1.0/30 target:self selector:@selector(floatStem:) userInfo:nil repeats:YES];
    [NSRunLoop.mainRunLoop addTimer:invitation forMode:NSRunLoopCommonModes];
}
-(void)floatStem:(NSTimer *)t{
    double age=CACurrentMediaTime()-liftedAt;
    if(state.duration<=60||age>=3.2||state.phase!=0||hidden||stem||NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion){
        [invitation invalidate];invitation=nil;lift=0;
    }else lift=pulp_lift(age);
    self.needsDisplay=YES;
}
-(void)change:(int)action value:(int64_t)value{
    int64_t now=clockMS(),before=state.phase,previous=shown;
    if(action==3||action==2||(action==1&&value!=state.duration&&!spinning&&!moving)){
        [settle invalidate];settle=nil;
        pressure=holdSince=detent=scrollRemainder=0;gestureHeld=NO;
        if(action==2)state.angle=state.duration/60.0;
    }
    if(action==3){
        moving=spinning=loose=stem=NO;
        distance=strain=lastScroll=0;
        frame=nil;
    }
    int64_t oldRest=state.rest;

    shown=pulp_cycle(&state,action,value,now);
    if(action==3)strain=detent=lastTurn=0;
    if(action==1 && !spinning && !loose && !strain && !moving)state.angle=state.duration/60.0;
    if(action==1 && state.duration<=60){[invitation invalidate];invitation=nil;lift=0;}
    if(action==1 && previous!=state.duration){
        if(previous && !spinning)[self invite];
    }
    if(action==2||action==3){[invitation invalidate];invitation=nil;lift=0;}
    BOOL transition=oldRest!=state.rest;
    if(transition){
        [prefs() setInteger:state.completed forKey:@"completed"];
        if(veil)[self frost:nil];
        if(action!=3)[self beep:oldRest==0||state.phase==0];
    }else if(state.phase==1 && before==0)[self beep:NO];
    else if(before==1 && state.phase==2 && ![prefs() boolForKey:@"silent"])[self cue:@"Pause"];
    if(transition||before!=state.phase)[self syncAudio];
    BOOL reduced=NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion;
    BOOL animating=state.phase==1 && !reduced && state.duration*1000-state.left<(state.rest?3000:920);
    if(reduced && state.phase!=0)state.fill=(double)state.left/(1000*state.duration);
    BOOL wasMoving=moving;
    if(hidden&&moving){moving=pulp_step(&state,0,YES);}
    if(moving)moving=pulp_step(&state,(now-lastTick)/1000.0,reduced);
    lastTick=now;
    BOOL brief=state.phase==1&&state.duration<=30&&!reduced&&!hidden;
    if(animating||transition||brief||shown!=previous||before!=state.phase||action||wasMoving||state.phase==3||!frame){
        if(!hidden) {frame=render(&state);self.needsDisplay=YES;}
        status.button.title=(state.phase==1||state.phase==2)?[@" " stringByAppendingString:digits(shown)]:@"";
        status.button.toolTip=@[@"Focus",@"Short break",@"Long break"][state.rest];
    }
    [timer invalidate];timer=nil;
    double interval=(moving||animating)&&!hidden?1.0/45.0:brief?MIN(1.0/24.0,state.left/1000.0):state.phase==1?((state.left-1)%1000+1)/1000.0:0;
    if(interval>0){
        timer=[NSTimer timerWithTimeInterval:interval target:self selector:@selector(tick:) userInfo:nil repeats:NO];
        [NSRunLoop.mainRunLoop addTimer:timer forMode:NSRunLoopCommonModes];
    }
}
-(void)tick:(NSTimer *)t{[self change:0 value:0];}
-(NSFont *)numberFont{
    NSFont *f=[NSFont systemFontOfSize:shown>=3600?28:34 weight:NSFontWeightBold];
    return [NSFont fontWithDescriptor:[f.fontDescriptor fontDescriptorWithDesign:NSFontDescriptorSystemDesignRounded] size:0]?:f;
}
-(void)drawRect:(NSRect)dirty{
    [[NSColor clearColor]setFill];NSRectFillUsingOperation(self.bounds,NSCompositingOperationCopy);
    if(!frame)frame=render(&state);
    [NSGraphicsContext saveGraphicsState];
    NSShadow *shadow=[NSShadow new];shadow.shadowBlurRadius=7;shadow.shadowOffset=NSMakeSize(0,-3);
    shadow.shadowColor=[NSColor colorWithWhite:0 alpha:0.55];[shadow set];
    [[NSColor colorWithWhite:0 alpha:.45]setFill];[[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(49,204,152,12)]fill];
    [NSGraphicsContext restoreGraphicsState];
    paintStem(frame,NSMakeRect(0,-10,250,232),stem?-2.5:lift);
    if(state.rest){
        NSString *label=state.rest==2?@"LONG BREAK":@"SHORT BREAK";
        NSDictionary *style=@{NSFontAttributeName:roundFace(10,NSFontWeightBold),NSForegroundColorAttributeName:NSColor.whiteColor,NSShadowAttributeName:shadow};
        [label drawAtPoint:NSMakePoint(125-[label sizeWithAttributes:style].width/2,217) withAttributes:style];
    }
    if(!editing){
        NSString *txt=digits(shown);
        NSColor *ink=[NSColor colorWithSRGBRed:1 green:.92 blue:.82 alpha:1];
        shadow.shadowBlurRadius=4;shadow.shadowOffset=NSMakeSize(0,-1);shadow.shadowColor=[NSColor colorWithWhite:0 alpha:.88];
        NSDictionary *attrs=@{NSFontAttributeName:self.numberFont,NSForegroundColorAttributeName:ink,NSShadowAttributeName:shadow,NSStrokeColorAttributeName:[NSColor colorWithWhite:0 alpha:.35],NSStrokeWidthAttributeName:@(-2)};
        NSSize sz=[txt sizeWithAttributes:attrs];
        [txt drawAtPoint:NSMakePoint(round(125-sz.width/2),226) withAttributes:attrs];
        if(hover&&nearControl){
            NSArray *symbols=@[[prefs() boolForKey:@"radio"]?@"radio.fill":@"radio",veil?@"snowflake.circle.fill":@"snowflake.circle",@"arrow.counterclockwise",@"ellipsis.circle"];
            for(int i=0;i<4;i++){
                NSImage *icon=[NSImage imageWithSystemSymbolName:symbols[i] accessibilityDescription:nil];
                [NSGraphicsContext saveGraphicsState];[shadow set];
                NSRect box=NSMakeRect(i%2?216:14,i<2?10:236,20,20);
                [[NSColor colorWithWhite:.12 alpha:.78]setFill];[[NSBezierPath bezierPathWithOvalInRect:NSInsetRect(box,-3,-3)]fill];
                [[icon imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPaletteColors:@[ink]]]drawInRect:box];
                [NSGraphicsContext restoreGraphicsState];
            }
        }
    }
}
-(void)mouseEntered:(NSEvent *)event{hover=YES;[self mouseMoved:event];}
-(void)mouseExited:(NSEvent *)event{hover=nearControl=NO;self.needsDisplay=YES;lastMotion=0;}
-(void)mouseMoved:(NSEvent *)event{
    NSPoint p=[self convertPoint:event.locationInWindow fromView:nil];
    BOOL near=(p.y<61||p.y>215)&&(p.x<62||p.x>188);
    if(near!=nearControl){nearControl=near;self.needsDisplay=YES;}
    double dt=event.timestamp-lastMotion;
    NSPoint previous=lastPoint;lastPoint=p;lastMotion=event.timestamp;
    if(dt<=0||dt>.15||spinning||editing||[prefs() boolForKey:@"dry"]||NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion)return;
    if(pulp_sweep(&state,p.x*4.488,(p.y+10)*4.49,(p.x-previous.x)/dt,(p.y-previous.y)/dt,dt)){
        if(!moving){lastTick=clockMS();moving=YES;[self change:0 value:0];}
    }
}
-(BOOL)onBase:(NSPoint)p{
    CGFloat u=(p.x-124)/83;
    return fabs(u)<1.04 && p.y>=190-11*u*u && p.y<=219;
}
-(void)resetCursorRects{
    [self addCursorRect:NSMakeRect(26,76,198,104) cursor:NSCursor.openHandCursor];
    [self addCursorRect:NSMakeRect(42,186,166,32) cursor:NSCursor.resizeLeftRightCursor];
    [self addCursorRect:NSMakeRect(67,14,116,63) cursor:NSCursor.pointingHandCursor];
}
-(void)mouseDown:(NSEvent *)event{
    [panel makeKeyWindow];[panel makeFirstResponder:self];
    NSPoint p=[self convertPoint:event.locationInWindow fromView:nil];
    if(p.y<46 && (p.x<46||p.x>204)){
        if(p.x<46){
            [prefs() setBool:![prefs() boolForKey:@"radio"] forKey:@"radio"];
            [self syncAudio];
        }else [self frost:nil];
        self.needsDisplay=YES;
    }else if(p.y>220){
        if(p.x<50)[self reset:nil];
        else if(p.x>200)[self rightMouseDown:event];
        else [self edit:nil];
    }else if([self onBase:p]){
        if(state.phase==1||state.phase==2)return;
        [self clearStop];spinning=YES;initial=state.duration;distance=0;lastTurn=detent=0;start=p;fine=(event.modifierFlags & NSEventModifierFlagShift)!=0;
        previousAngle=atan2(p.x-125,p.y-109);circular=NO;
    }else if(p.y<80&&fabs(p.x-125)<70){stem=YES;self.needsDisplay=YES;}
    else {
        dragging=YES;lastMotion=0;
        dragOrigin=panel.frame.origin;dragScreen=NSEvent.mouseLocation;
    }
}
-(void)testClick:(id)sender{
    [NSHapticFeedbackManager.defaultPerformer performFeedbackPattern:NSHapticFeedbackPatternGeneric performanceTime:NSHapticFeedbackPerformanceTimeNow];
}
-(void)clearStop{
    [settle invalidate];settle=nil;
    pressure=holdSince=detent=scrollRemainder=0;
    gestureHeld=NO;
    if(!loose)state.angle=state.duration/60.0;
}
-(void)settleRing:(NSTimer *)sender{
    double t=MIN(1,(CACurrentMediaTime()-springStart)/.21);
    state.angle=state.duration/60.0+springOffset*(1-t)*(1-t)*cos(5*t);
    frame=nil;self.needsDisplay=YES;
    if(t>=1){[settle invalidate];settle=nil;}
}
-(void)releaseRing{
    [settle invalidate];settle=nil;
    springOffset=state.angle-state.duration/60.0;
    if(loose||strain||fabs(springOffset)<.001)return;
    if(NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion){
        state.angle=state.duration/60.0;frame=nil;self.needsDisplay=YES;return;
    }
    springStart=CACurrentMediaTime();
    settle=[NSTimer timerWithTimeInterval:1.0/45 target:self selector:@selector(settleRing:) userInfo:nil repeats:YES];
    [NSRunLoop.mainRunLoop addTimer:settle forMode:NSRunLoopCommonModes];
}
-(BOOL)heldAtStop:(double)amount wheel:(BOOL)wheel{
    if(!detent)return NO;
    double age=CACurrentMediaTime()-holdSince;
    if(detent*amount<=0 || (wheel && !gestureHeld && age>.23)){
        [self clearStop];return NO;
    }
    // Absorb the fast tail of a swipe. Only deliberate follow-through counts.
    double push=MIN(3.0,fabs(amount));
    if(age<.14 || (gestureHeld && fabs(amount)>12)){
        pressure=copysign(MIN(2.0,push),amount);
    }else{
        pressure+=copysign(push,amount);
    }
    if(fabs(pressure)>=9){
        [self clearStop];
        return NO;
    }
    state.angle=state.duration/60.0+pulp_tension(pressure);
    frame=nil;self.needsDisplay=YES;
    [self releaseRing];
    return YES;
}
-(void)rotateBy:(double)delta{[self rotateBy:delta wheel:NO];}
-(void)rotateBy:(double)delta wheel:(BOOL)wheel{
    if(!delta)return;
    BOOL feedback=![prefs() boolForKey:@"noHaptic"];
    if(state.duration==0 && delta<0){
        if(!loose){
            strain-=delta;
            if(strain<23){
                state.angle=90-strain*.045;
                [self change:0 value:0];frame=render(&state);self.needsDisplay=YES;
                return;
            }
            loose=YES;
            if(feedback)[NSHapticFeedbackManager.defaultPerformer performFeedbackPattern:NSHapticFeedbackPatternGeneric performanceTime:NSHapticFeedbackPerformanceTimeNow];
        }
        pulp_turn(&state,0,delta,delta,fine);
        [self change:1 value:0];return;
    }
    if(loose||strain){loose=NO;strain=0;initial=0;distance=0;state.angle=0;}
    double stamp=CACurrentMediaTime();
    double elapsed=lastTurn?stamp-lastTurn:MAX(.05,fabs(delta)/60.0);
    lastTurn=stamp;
    if(!fine){
        double velocity=delta/MAX(.008,elapsed);
        if(!wheel)delta*=pulp_gain(velocity);
        if(!wheel && [self heldAtStop:delta wheel:NO])return;
    }
    distance+=delta;
    int64_t target=pulp_turn(&state,initial,distance,delta,fine);
    BOOL landmark=NO;
    if(!fine && target!=state.duration){
        int64_t stop=pulp_stop(state.duration,target,state.focus);
        if(stop){
            detent=target>state.duration?1:-1;
            target=stop;initial=stop;distance=scrollRemainder=0;
            state.angle=stop/60.0;landmark=YES;
            holdSince=stamp;pressure=0;
        }
    }
    if(target>0 && target<35999){
        double fraction=distance/6.0-round(distance/6.0);
        state.angle=target/60.0+fraction*(fine?1.0/60.0:1.0);
    }
    BOOL major=target==0||landmark||(target!=state.duration&&target%300==0);
    // Leave the preferred stop distinct during a stream of trackpad deltas.
    if(target!=state.duration && feedback && (landmark||target==0||(!gestureHeld&&(major||clockMS()-lastClick>85)))){
        [NSHapticFeedbackManager.defaultPerformer performFeedbackPattern:(target==0||landmark)?NSHapticFeedbackPatternGeneric:major?NSHapticFeedbackPatternLevelChange:NSHapticFeedbackPatternAlignment performanceTime:NSHapticFeedbackPerformanceTimeNow];lastClick=clockMS();
    }
    if(landmark){
        pressure=detent*1.65;
        state.angle+=pulp_tension(pressure);
        [self releaseRing];
    }
    if(!moving)lastTick=clockMS();moving=YES;
    [self change:1 value:target];
    if(target==0){state.angle=0;frame=nil;self.needsDisplay=YES;}
    if(target==0||target==35999){initial=target;distance=0;}
}
-(void)mouseDragged:(NSEvent *)event{
    if(dragging){
        NSPoint mouse=NSEvent.mouseLocation;
        NSRect next=panel.frame;
        next.origin=NSMakePoint(dragOrigin.x+mouse.x-dragScreen.x,dragOrigin.y+mouse.y-dragScreen.y);
        NSPoint old=panel.frame.origin;
        [panel setFrameOrigin:next.origin];
        if(!NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion){
            pulp_drag(&state,next.origin.x-old.x,old.y-next.origin.y);
            if(!moving){moving=YES;lastTick=clockMS();[self change:0 value:0];}
        }
        return;
    }
    if(!spinning)return;
    NSPoint p=[self convertPoint:event.locationInWindow fromView:nil];
    double angle=atan2(p.x-125,p.y-109);
    if(p.y<166)circular=YES;
    double delta=circular?remainder(angle-previousAngle,2*M_PI)*540/(2*M_PI):p.x-start.x;
    previousAngle=angle;start=p;
    [self rotateBy:delta];
}
-(void)scrollWheel:(NSEvent *)event{
    if(spinning||editing||state.phase==1||state.phase==2||event.momentumPhase!=NSEventPhaseNone)return;
    NSPoint location=[self convertPoint:event.locationInWindow fromView:nil];

    BOOL precise=(event.modifierFlags & NSEventModifierFlagShift)!=0;
    if(event.phase==NSEventPhaseEnded||event.phase==NSEventPhaseCancelled){
        lastScroll=0;detent=pressure=scrollRemainder=0;gestureHeld=NO;
        [self releaseRing];
        if(!loose&&strain){strain=0;state.angle=0;[self change:1 value:0];}
        return;
    }
    if(!NSPointInRect(location,NSMakeRect(12,12,226,257)))return;
    if(!event.scrollingDeltaX&&!event.scrollingDeltaY)return;
    if(!lastScroll||event.timestamp-lastScroll>.25||event.phase==NSEventPhaseBegan||precise!=fine){
        [self clearStop];
        initial=state.duration;distance=0;lastTurn=0;fine=precise;
    }
    gestureHeld=event.phase!=NSEventPhaseNone;
    lastScroll=event.timestamp;
    double dx=event.scrollingDeltaX,dy=event.scrollingDeltaY;
    double amount=fabs(dx)>fabs(dy)?dx:dy;
    [self wheelAmount:amount preciseDevice:event.hasPreciseScrollingDeltas];
}
-(void)wheelAmount:(double)amount preciseDevice:(BOOL)trackpad{
    if(!amount)return;
    if(!fine && [self heldAtStop:trackpad?amount*.45:copysign(3,amount) wheel:YES])return;
    if(!detent && settle)[self clearStop];
    if(!trackpad){
        [self rotateBy:copysign(6,amount) wheel:YES];
        return;
    }
    if(scrollRemainder*amount<0)scrollRemainder=0;
    scrollRemainder+=amount;
    double ticks=trunc(scrollRemainder/14.0);
    if(ticks==0)return;
    scrollRemainder-=ticks*14;
    [self rotateBy:ticks*6 wheel:YES];

}
-(void)mouseUp:(NSEvent *)event{
    dragging=NO;
    if(strain&&!loose){strain=0;state.angle=0;[self change:1 value:0];}
    if(spinning && !loose){
        [self clearStop];
        state.angle=state.duration/60.0;
        frame=nil;self.needsDisplay=YES;
        if(distance!=0)[self invite];
    }
    spinning=NO;
    if(stem){stem=NO;[self toggle:nil];}
}
-(void)rightMouseDown:(NSEvent *)e{[NSMenu popUpContextMenu:options withEvent:e forView:self];}
-(void)keyDown:(NSEvent *)e{
    if([e.charactersIgnoringModifiers isEqual:@"0"]){[self reset:nil];return;}
    if(e.keyCode==49){[self toggle:nil];return;}
    if(e.keyCode==53){if(veil)[self frost:nil];else [self hide:nil];return;}
    if(e.keyCode==36){[self edit:nil];return;}
    if(e.keyCode==123||e.keyCode==124){
        if(state.phase==0)[self change:1 value:state.duration+(e.keyCode==123?-1:1)*((e.modifierFlags&NSEventModifierFlagShift)?1:60)];
        return;
    }
    [super keyDown:e];
}
-(BOOL)performKeyEquivalent:(NSEvent *)e{
    if((e.modifierFlags&NSEventModifierFlagCommand)&&!editing){
        if([e.charactersIgnoringModifiers isEqual:@"r"]){[self reset:nil];return YES;}
        if([e.charactersIgnoringModifiers isEqual:@"w"]){[self hide:nil];return YES;}
        if([e.charactersIgnoringModifiers isEqual:@"q"]){[NSApp terminate:nil];return YES;}
    }
    return [super performKeyEquivalent:e];
}
-(void)edit:(id)sender{
    if(state.phase==1||state.phase==2){NSBeep();return;}
    if(editing)return;
    [NSApp activateIgnoringOtherApps:YES];[self show:nil];
    editing=YES;
    entry=[[NSTextField alloc]initWithFrame:NSMakeRect(39,224,172,42)];
    entry.font=[NSFont monospacedDigitSystemFontOfSize:26 weight:NSFontWeightMedium];entry.alignment=NSTextAlignmentCenter;
    entry.stringValue=digits(state.duration);entry.delegate=self;entry.bezelStyle=NSTextFieldRoundedBezel;
    [self addSubview:entry];[panel makeFirstResponder:entry];[entry.currentEditor selectAll:nil];self.needsDisplay=YES;
}
-(void)controlTextDidEndEditing:(NSNotification *)note{
    if(!editing)return;
    editing=NO;
    NSString *entryText=entry.stringValue;
    NSData *data=[entry.stringValue dataUsingEncoding:NSUTF8StringEncoding];
    int64_t seconds=pulp_parse(data.bytes,data.length);
    [entry removeFromSuperview];entry=nil;
    if([note.userInfo[@"NSTextMovement"] integerValue]!=NSCancelTextMovement){
        if(seconds){loose=NO;strain=0;state.angle=seconds/60.0;[self change:1 value:seconds];}
        else if([entryText rangeOfCharacterFromSet:[NSCharacterSet characterSetWithCharactersInString:@"0:"].invertedSet].location==NSNotFound&&[entryText containsString:@"0"])[self reset:nil];
        else NSBeep();
    }
    self.needsDisplay=YES;
}
-(void)toggle:(id)sender{if(editing)[panel makeFirstResponder:self];[self change:2 value:0];}
-(void)reset:(id)sender{
    [panel makeFirstResponder:self];

    [self change:3 value:0];

    if(veil)[self frost:nil];
}
-(void)show:(id)sender{[panel makeKeyAndOrderFront:nil];[panel makeFirstResponder:self];}
-(void)hide:(id)sender{[panel orderOut:nil];if(veil)[self frost:nil];}
-(void)frost:(id)sender{
    self.needsDisplay=YES;
    if(veil){[veil orderOut:nil];veil=nil;[self updateLevel];return;}
    // Restrict attention to the foremost regular window on the active display.
    NSArray *list=CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly|kCGWindowListExcludeDesktopElements,kCGNullWindowID));
    for(NSDictionary *w in list){
        if([w[(id)kCGWindowLayer] intValue]!=0||[w[(id)kCGWindowOwnerPID] intValue]==getpid())continue;
        CGRect r; if(!CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(id)kCGWindowBounds],&r)||r.size.width<110||r.size.height<80)continue;
        r.origin.y=NSMaxY(NSScreen.screens.firstObject.frame)-CGRectGetMaxY(r);
        NSScreen *screen=panel.screen;
        for(NSScreen *candidate in NSScreen.screens)if(NSPointInRect(NSMakePoint(NSMidX(r),NSMidY(r)),candidate.frame))screen=candidate;
        veil=[[NSWindow alloc]initWithContentRect:screen.visibleFrame styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
        veil.opaque=NO;veil.backgroundColor=NSColor.clearColor;veil.hasShadow=NO;veil.ignoresMouseEvents=YES;
        veil.collectionBehavior=NSWindowCollectionBehaviorTransient|NSWindowCollectionBehaviorIgnoresCycle;
        NSVisualEffectView *v=[[NSVisualEffectView alloc]initWithFrame:veil.contentView.bounds];
        v.material=NSVisualEffectMaterialMenu;
        v.blendingMode=NSVisualEffectBlendingModeBehindWindow;
        v.state=NSVisualEffectStateActive;
        veil.contentView=v;
        // Retain the live blur while allowing a trace of the underlying detail.
        veil.alphaValue=NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceTransparency?.25:.91;
        [veil orderWindow:NSWindowBelow relativeTo:[w[(id)kCGWindowNumber] integerValue]];
        [self updateLevel];return;
    }
    NSBeep();
}
-(void)pref:(NSMenuItem *)item{
    NSString *key=item.representedObject;
    [prefs() setBool:![prefs() boolForKey:key] forKey:key];
    [self updateLevel];[self syncAudio];
}
-(void)volume:(NSSlider *)slider{[prefs() setFloat:slider.floatValue forKey:@"volume"];[self syncAudio];}
-(void)station:(id)sender{
    NSAlert *a=[NSAlert new];a.messageText=@"Radio during focus";
    a.informativeText=@"Paste an authorized HTTPS radio stream. Leave blank to return to Lofi Beats on laut.fm.";
    NSTextField *field=[[NSTextField alloc]initWithFrame:NSMakeRect(0,0,320,26)];
    field.stringValue=[prefs() stringForKey:@"stream"]?:@"";field.placeholderString=@"https://…";a.accessoryView=field;
    [a addButtonWithTitle:@"Save"];[a addButtonWithTitle:@"Cancel"];a.window.initialFirstResponder=field;
    [NSApp activateIgnoringOtherApps:YES];if([a runModal]!=NSAlertFirstButtonReturn)return;
    NSURL *url=[NSURL URLWithString:field.stringValue];
    if(field.stringValue.length&&(![url.scheme.lowercaseString isEqual:@"https"]||!url.host.length)){NSBeep();return;}
    [prefs() setInteger:1 forKey:@"source"];[prefs() setObject:field.stringValue forKey:@"stream"];if(field.stringValue.length)[prefs() setBool:YES forKey:@"radio"];[radio pause];radio=nil;[self syncAudio];
}
-(void)useDefault:(id)sender{
    [prefs() removeObjectForKey:@"stream"];[radio pause];radio=nil;[self syncAudio];
}
-(void)listen:(id)sender{[NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"https://laut.fm/lofi-beats"]];}
-(NSMenuItem *)add:(NSString *)title action:(SEL)selector to:(NSMenu *)menu{
    NSMenuItem *item=[menu addItemWithTitle:title action:selector keyEquivalent:@""];item.target=self;return item;
}
-(void)option:(NSString *)title key:(NSString *)key to:(NSMenu *)menu inverted:(BOOL)inv{
    NSMenuItem *item=[self add:title action:@selector(pref:) to:menu];item.representedObject=key;
    item.state=([prefs() boolForKey:key]!=inv)?NSControlStateValueOn:NSControlStateValueOff;
}
-(void)menuNeedsUpdate:(NSMenu *)menu{
    [menu removeAllItems];
    [self add:@[@"Start focus",@"Pause",@"Resume",@"Repeat session"][state.phase] action:@selector(toggle:) to:menu];
    if(state.phase==0||state.phase==3)[self add:@"Set duration…" action:@selector(edit:) to:menu];
    [self add:@"Focus & breaks…" action:@selector(durations:) to:menu];
    [self add:@"Reset" action:@selector(reset:) to:menu];
    [menu addItem:NSMenuItem.separatorItem];
    [self add:panel.visible?@"Hide timer":@"Show timer" action:panel.visible?@selector(hide:):@selector(show:) to:menu];
    [self option:@"Keep on top" key:@"pin" to:menu inverted:NO];
    NSString *frostTitle=veil?@"Clear frost":@"Frost behind front window";
    [self add:hotKey?[frostTitle stringByAppendingString:@"    ⌃⌥F"]:frostTitle action:@selector(frost:) to:menu];
    NSMenu *sound=[NSMenu new];[self add:@"Sound & radio" action:NULL to:menu].submenu=sound;
    [self option:@"Mute" key:@"mute" to:sound inverted:NO];
    [self option:@"Timer sounds" key:@"silent" to:sound inverted:YES];
    NSSlider *slider=[NSSlider sliderWithValue:[prefs() floatForKey:@"volume"] minValue:0 maxValue:1 target:self action:@selector(volume:)];
    slider.frame=NSMakeRect(0,0,205,28);slider.accessibilityLabel=@"Volume";
    [self add:@"Background volume" action:NULL to:sound];
    [self add:@"Volume" action:NULL to:sound].view=slider;
    [sound addItem:NSMenuItem.separatorItem];
    for(NSString *cue in @[@"Start",@"Pause",@"Finish"]){
        [self add:[@"Preview " stringByAppendingString:cue.lowercaseString] action:@selector(preview:) to:sound].representedObject=cue;
    }
    [self add:@"Chime volume" action:NULL to:sound];
    NSSlider *cues=[NSSlider sliderWithValue:[prefs() floatForKey:@"cueVolume"] minValue:0 maxValue:1 target:self action:@selector(cueVolume:)];
    cues.frame=NSMakeRect(0,0,205,28);cues.accessibilityLabel=@"Chime volume";
    [self add:@"Cue level" action:NULL to:sound].view=cues;
    BOOL custom=[prefs() stringForKey:@"stream"].length>0;
    [sound addItem:NSMenuItem.separatorItem];
    [self add:@"During focus" action:NULL to:sound];
    NSInteger selection=[prefs() boolForKey:@"radio"]?[prefs() integerForKey:@"source"]:0;
    NSArray *choices=@[@"Off",custom?@"Custom radio":@"Lofi Beats",@"White noise",@"Brown noise"];
    for(int i=0;i<4;i++){
        NSMenuItem *item=[self add:choices[i] action:@selector(source:) to:sound];
        item.tag=i;item.state=i==selection;
    }
    if(state.phase!=1||state.rest){
        [self add:@"Preview white noise" action:@selector(previewNoise:) to:sound].representedObject=@"White";
        [self add:@"Preview brown noise" action:@selector(previewNoise:) to:sound].representedObject=@"Brown";
    }
    if(radio.currentItem.status==AVPlayerItemStatusFailed)[self add:@"Station unavailable · Toggle to retry" action:NULL to:sound];
    if(custom)[self add:@"Use Lofi Beats instead" action:@selector(useDefault:) to:sound];
    [self add:@"Custom station…" action:@selector(station:) to:sound];
    if(!custom)[self add:@"Lofi Beats on laut.fm ↗" action:@selector(listen:) to:sound];
    [self option:@"Pointer ripples" key:@"dry" to:menu inverted:YES];
    [self option:@"Dial haptics" key:@"noHaptic" to:menu inverted:YES];
    [self add:@"Test dial click" action:@selector(testClick:) to:menu];
    [menu addItem:NSMenuItem.separatorItem];
    [self add:@"Show guide…" action:@selector(guide:) to:menu];
    [self add:@"Quit Pulp" action:@selector(terminate:) to:menu].target=NSApp;
}
#import "Guide.inc"
#ifdef SMOKE
#import "Smoke.inc"
#import "Capture.inc"
#endif
@end
int main(int argc,const char **argv){@autoreleasepool{
    [NSApplication sharedApplication];[NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
    Pulp *app=[[Pulp alloc]initWithFrame:NSMakeRect(0,0,250,274)];
    NSApp.delegate=app;[NSApp run];(void)app;
}return 0;}
