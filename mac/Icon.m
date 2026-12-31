#import "Glass.m"
int main(void){@autoreleasepool{
    [NSApplication sharedApplication];
    pulp_Session s={.fill=.72,.slope=.065};
    NSBitmapImageRep *image=render(&s);
    for(int i=16;i<=512;i*=2)for(int scale=1;scale<=2;scale++){
        int n=i*scale;
        NSBitmapImageRep *rep=[[NSBitmapImageRep alloc]initWithBitmapDataPlanes:NULL pixelsWide:n pixelsHigh:n bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
        [NSGraphicsContext saveGraphicsState];
        NSGraphicsContext.currentContext=[NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
        NSAffineTransform *tr=[NSAffineTransform transform];
        [tr translateXBy:0 yBy:n];[tr scaleXBy:n/1024. yBy:-n/1024.];[tr concat];
        NSGraphicsContext.currentContext=[NSGraphicsContext graphicsContextWithCGContext:NSGraphicsContext.currentContext.CGContext flipped:YES];
        NSBezierPath *base=[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(100,100,824,824) xRadius:184 yRadius:184];
        NSGradient *gradient=[[NSGradient alloc]initWithStartingColor:[NSColor colorWithWhite:.31 alpha:1] endingColor:[NSColor colorWithWhite:.06 alpha:1]];
        [gradient drawInBezierPath:base angle:90];
        paint(image,NSMakeRect(80,65,864,802));
        [NSGraphicsContext restoreGraphicsState];
        NSString *path=[NSString stringWithFormat:@"build/Pulp.iconset/icon_%dx%d%@.png",i,i,scale==1?@"":@"@2x"];
        [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}]writeToFile:path atomically:YES];
    }
}}
