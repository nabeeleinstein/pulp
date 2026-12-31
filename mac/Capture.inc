// Preview a focus session without affecting real preferences or playing audio.
-(void)capture:(NSString *)name{
    [self display];
    NSBitmapImageRep *image=[self bitmapImageRepForCachingDisplayInRect:self.bounds];
    [self cacheDisplayInRect:self.bounds toBitmapImageRep:image];
    NSData *png=[image representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    NSCAssert(([png writeToFile:[NSString stringWithFormat:@"docs/images/%@.png",name] atomically:YES]),@"Screenshot failed");
}
-(void)samplePhase:(NSString *)label{
    struct rusage baseline,end;
    getrusage(RUSAGE_SELF,&baseline);
    double t=CACurrentMediaTime();
    [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:10]];
    getrusage(RUSAGE_SELF,&end);
    double used=(end.ru_utime.tv_sec-baseline.ru_utime.tv_sec)+(end.ru_stime.tv_sec-baseline.ru_stime.tv_sec)+
        (end.ru_utime.tv_usec-baseline.ru_utime.tv_usec+end.ru_stime.tv_usec-baseline.ru_stime.tv_usec)/1e6;
    printf("%s %.3f%% CPU, %.1f MiB peak RSS, %lld seconds left\n",label.UTF8String,100*used/(CACurrentMediaTime()-t),end.ru_maxrss/1048576.,shown);
    fflush(stdout);
}
-(void)captureSession{
    [prefs() setBool:YES forKey:@"mute"];
    [prefs() setBool:NO forKey:@"radio"];
    [prefs() setBool:YES forKey:@"dry"];
    state.focus=1500;state.short_break=300;state.completed=0;state.every=4;
    [self reset:nil];
    hover=NO;
    [self capture:@"ready"];
    [self samplePhase:@"Idle"];
    [self toggle:nil];
    state.deadline=clockMS()+1062000;
    [self change:0 value:0];
    [self capture:@"focus"];
    [self samplePhase:@"Focus"];
    state.deadline=clockMS()-4000;
    [self change:0 value:0];
    [self capture:@"break"];
    [self guide:nil];[guidePanel display];
    NSView *card=guidePanel.contentView;
    NSBitmapImageRep *shot=[card bitmapImageRepForCachingDisplayInRect:card.bounds];
    [card cacheDisplayInRect:card.bounds toBitmapImageRep:shot];
    [[shot representationUsingType:NSBitmapImageFileTypePNG properties:@{}]writeToFile:@"docs/images/guide.png" atomically:YES];
    exit(0);
}
