static NSFont *roundFace(CGFloat size,CGFloat weight){
    NSFont *base=[NSFont systemFontOfSize:size weight:weight];
    return [NSFont fontWithDescriptor:[base.fontDescriptor fontDescriptorWithDesign:NSFontDescriptorSystemDesignRounded] size:0]?:base;
}
@interface GuideCard:NSView
@property(strong) NSBitmapImageRep *sample;
@end
@implementation GuideCard
-(BOOL)isFlipped{return YES;}
-(void)label:(NSString *)title x:(double)x y:(double)y size:(double)size strong:(BOOL)bold{
    NSColor *ink=bold?[NSColor colorWithSRGBRed:1 green:.94 blue:.84 alpha:1]:[NSColor colorWithWhite:.96 alpha:.85];
    NSDictionary *a=@{NSFontAttributeName:roundFace(size,bold?NSFontWeightBold:NSFontWeightMedium),NSForegroundColorAttributeName:ink};
    [title drawAtPoint:NSMakePoint(round(x-[title sizeWithAttributes:a].width/2),y) withAttributes:a];
}
-(void)arrow:(NSPoint)a bend:(NSPoint)b end:(NSPoint)c{
    NSBezierPath *p=[NSBezierPath bezierPath];
    [p moveToPoint:a];[p curveToPoint:c controlPoint1:b controlPoint2:b];
    double angle=atan2(c.y-b.y,c.x-b.x);
    for(int i=-1;i<=1;i+=2){
        [p moveToPoint:c];[p lineToPoint:NSMakePoint(c.x-8*cos(angle+i*.5),c.y-8*sin(angle+i*.5))];
    }
    [[NSColor colorWithSRGBRed:.77 green:.91 blue:.71 alpha:.95]setStroke];
    p.lineWidth=1.8;p.lineCapStyle=NSLineCapStyleRound;[p stroke];
}
-(void)drawRect:(NSRect)dirty{
    [[NSColor colorWithRed:.055 green:.065 blue:.073 alpha:.66]setFill];NSRectFillUsingOperation(self.bounds,NSCompositingOperationSourceOver);
    [self label:@"Meet Pulp" x:274 y:23 size:30 strong:YES];
    [self label:@"Tap once to focus. Breaks start automatically." x:274 y:63 size:15 strong:NO];
    paint(self.sample,NSMakeRect(156,93,236,219));
    [self label:@"25:00" x:274 y:316 size:32 strong:YES];
    [self label:@"Tap the stem" x:445 y:112 size:16 strong:YES];
    [self label:@"Start or pause" x:445 y:134 size:14 strong:NO];
    [self arrow:NSMakePoint(379,127) bend:NSMakePoint(353,108) end:NSMakePoint(318,125)];
    [self label:@"Drag the glass" x:91 y:160 size:16 strong:YES];
    [self label:@"Move the timer" x:91 y:182 size:14 strong:NO];
    [self arrow:NSMakePoint(107,209) bend:NSMakePoint(111,237) end:NSMakePoint(158,229)];
    [self label:@"Turn the base" x:458 y:254 size:16 strong:YES];
    [self label:@"Drag or scroll" x:458 y:276 size:14 strong:NO];
    [self arrow:NSMakePoint(437,303) bend:NSMakePoint(411,323) end:NSMakePoint(362,298)];
    [self label:@"Click the time" x:97 y:319 size:16 strong:YES];
    [self label:@"Type minutes or m:ss" x:97 y:341 size:13 strong:NO];
    [self arrow:NSMakePoint(163,333) bend:NSMakePoint(185,316) end:NSMakePoint(216,332)];
    [self label:@"Right-click for Focus & breaks or Sound & radio." x:274 y:393 size:14 strong:NO];
}
@end
@interface HelpPanel:Vessel
@property(weak) id owner;
@end
@implementation HelpPanel
-(void)keyDown:(NSEvent *)event{
    if(event.keyCode==53||event.keyCode==36||event.keyCode==49)[NSApp sendAction:@selector(dismissGuide:) to:self.owner from:self];
    else [super keyDown:event];
}
@end
