#import <Cocoa/Cocoa.h>
#import "../pulp.h"

static NSData *texture;
static NSBezierPath *profile;
static void prepareGlass(void) {
    NSURL *resource=[NSBundle.mainBundle URLForResource:@"Glass" withExtension:@"lzfse"];
    NSData *compressed=[NSData dataWithContentsOfURL:resource];
    texture=[compressed decompressedDataUsingAlgorithm:NSDataCompressionAlgorithmLZFSE error:nil];
    NSCAssert(texture.length==561*521*4,@"Invalid glass texture");
    profile=[NSBezierPath bezierPath];
    #define C(a,b,c,d,e,f) [profile curveToPoint:NSMakePoint(e,f) controlPoint1:NSMakePoint(a,b) controlPoint2:NSMakePoint(c,d)]
    [profile moveToPoint:NSMakePoint(186,839)];
    C(-38,646,56,338,300,299);
    C(215,304,305,195,466,215);
    C(495,203,524,200,554,205);
    C(590,128,665,94,708,108);
    C(733,115,737,151,710,156);
    C(677,161,658,178,644,207);
    [profile lineToPoint:NSMakePoint(688,216)];
    C(835,194,919,312,843,298);
    C(1077,350,1130,670,922,838);
    C(926,852,924,936,923,941);
    C(916,1038,206,1045,186,944);
    [profile closePath];
    #undef C
}

static NSBitmapImageRep *render(pulp_Session *s) {
    if(!texture) prepareGlass();
    NSBitmapImageRep *img=[[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:561 pixelsHigh:521 bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bitmapFormat:NSBitmapFormatAlphaNonpremultiplied bytesPerRow:561*4 bitsPerPixel:32];
    memcpy(img.bitmapData,texture.bytes,texture.length);
    pulp_glass(s,texture.bytes,texture.length,img.bitmapData,texture.length);
    NSCAssert(!blood_last_trap_code(),@"Glass error %s",blood_last_trap_msg());
    return img;
}

static void paint(NSBitmapImageRep *image,NSRect rect) {
    [NSGraphicsContext saveGraphicsState];
    NSAffineTransform *tr=[NSAffineTransform transform];
    [tr translateXBy:rect.origin.x yBy:rect.origin.y];
    [tr scaleXBy:rect.size.width/1122.0 yBy:rect.size.height/1042.0];
    [tr concat];
    [profile addClip];
    [image drawInRect:NSMakeRect(0,0,1122,1042) fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:1 respectFlipped:YES hints:nil];
    [NSGraphicsContext restoreGraphicsState];
}

// Keep the vessel, engraved ring and countdown fixed while the calyx lifts.
static void paintStem(NSBitmapImageRep *img,NSRect rect,CGFloat rise){
    if(fabs(rise)<.05){paint(img,rect);return;}
    [NSGraphicsContext saveGraphicsState];
    NSAffineTransform *tr=[NSAffineTransform transform];
    [tr translateXBy:rect.origin.x yBy:rect.origin.y];[tr scaleXBy:rect.size.width/1122.0 yBy:rect.size.height/1042.0];[tr concat];
    NSBezierPath *leaves=[NSBezierPath bezierPath];
    [leaves moveToPoint:NSMakePoint(261,299)];
    [leaves curveToPoint:NSMakePoint(415,298) controlPoint1:NSMakePoint(302,298) controlPoint2:NSMakePoint(353,285)];
    [leaves curveToPoint:NSMakePoint(409,395) controlPoint1:NSMakePoint(393,324) controlPoint2:NSMakePoint(376,401)];
    [leaves curveToPoint:NSMakePoint(578,330) controlPoint1:NSMakePoint(464,377) controlPoint2:NSMakePoint(504,335)];
    [leaves curveToPoint:NSMakePoint(756,401) controlPoint1:NSMakePoint(647,331) controlPoint2:NSMakePoint(725,401)];
    [leaves curveToPoint:NSMakePoint(743,298) controlPoint1:NSMakePoint(788,401) controlPoint2:NSMakePoint(769,329)];
    [leaves curveToPoint:NSMakePoint(877,303) controlPoint1:NSMakePoint(790,287) controlPoint2:NSMakePoint(837,298)];
    [leaves lineToPoint:NSMakePoint(882,0)];[leaves lineToPoint:NSMakePoint(252,0)];[leaves closePath];
    NSRect full=NSMakeRect(0,0,1122,1042);
    [NSGraphicsContext saveGraphicsState];
    NSBezierPath *body=[NSBezierPath bezierPathWithRect:full];
    [body appendBezierPath:leaves];body.windingRule=NSWindingRuleEvenOdd;[body addClip];
    paint(img,full);[NSGraphicsContext restoreGraphicsState];
    if(rise>0){
        [NSGraphicsContext saveGraphicsState];[leaves addClip];[profile addClip];
        NSBezierPath *seat=[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(210,278,700,356)];[seat addClip];
        [[[NSGradient alloc]initWithStartingColor:[NSColor colorWithRed:.13 green:.21 blue:.16 alpha:.9] endingColor:[NSColor colorWithWhite:.07 alpha:.9]]drawInRect:NSMakeRect(215,273,690,150) angle:90];
        [NSGraphicsContext restoreGraphicsState];
    }
    NSAffineTransform *move=[NSAffineTransform transform];[move translateXBy:0 yBy:-rise*1122.0/rect.size.width];[move concat];
    [leaves addClip];paint(img,full);
    [NSGraphicsContext restoreGraphicsState];
}
