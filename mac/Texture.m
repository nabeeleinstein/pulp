#import <Cocoa/Cocoa.h>
int main(void){@autoreleasepool{
    NSImage *art=[[NSImage alloc] initWithContentsOfFile:[NSBundle.mainBundle pathForResource:@"Reference" ofType:@"png"]];
    NSCAssert(art,@"Missing glass texture");
    NSMutableData *pixels=[NSMutableData dataWithLength:561*521*4];
    CGColorSpaceRef cs=CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef c=CGBitmapContextCreate(pixels.mutableBytes,561,521,8,561*4,cs,(CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGContextSetInterpolationQuality(c,kCGInterpolationHigh);
    CGContextDrawImage(c,CGRectMake(0,-180,561,701),[art CGImageForProposedRect:NULL context:nil hints:nil]);
    CGContextRelease(c);
    CGColorSpaceRelease(cs);
    NSData *compressed=[pixels compressedDataUsingAlgorithm:NSDataCompressionAlgorithmLZFSE error:nil];
    return [compressed writeToFile:@"Assets/Glass.lzfse" atomically:YES]?0:1;
}}
