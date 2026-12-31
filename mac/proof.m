#import "Glass.m"
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication];
    pulp_Session s={.duration=1500};
    for(int i=0;i<5;i++){
        s.fill=(double[]){1,.708,.18,0,1}[i];
        s.green=i==4;
        s.slope=i==1?.063:0;
        NSBitmapImageRep *img=render(&s);
        NSImage *page=[[NSImage alloc] initWithSize:NSMakeSize(561,521)];
        [page lockFocusFlipped:YES];
        [[NSColor colorWithWhite:0.19 alpha:1]setFill];NSRectFill(NSMakeRect(0,0,561,521));
        paint(img,NSMakeRect(0,0,561,521));
        [page unlockFocus];
        [[[NSBitmapImageRep imageRepWithData:page.TIFFRepresentation] representationUsingType:NSBitmapImageFileTypePNG properties:@{}]writeToFile:[NSString stringWithFormat:@"build/proof%d.png",i] atomically:YES];
    }
    double start=CFAbsoluteTimeGetCurrent();
    for(int i=0;i<60;i++) @autoreleasepool {render(&s);}
    printf("%.2f ms/frame\n",(CFAbsoluteTimeGetCurrent()-start)*1000/60);
} }
