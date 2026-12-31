-(void)guide:(id)sender{
    [NSApp activateIgnoringOtherApps:YES];
    if(guidePanel){[guidePanel makeKeyAndOrderFront:nil];return;}
    HelpPanel *help=[[HelpPanel alloc]initWithContentRect:NSMakeRect(0,0,548,488) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
    help.owner=self;guidePanel=help;
    help.opaque=NO;help.backgroundColor=NSColor.clearColor;help.hasShadow=YES;
    help.movableByWindowBackground=YES;help.hidesOnDeactivate=NO;help.level=NSFloatingWindowLevel;
    NSVisualEffectView *frost=[[NSVisualEffectView alloc]initWithFrame:help.contentView.bounds];
    frost.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
    frost.material=NSVisualEffectMaterialHUDWindow;frost.blendingMode=NSVisualEffectBlendingModeBehindWindow;
    frost.state=NSVisualEffectStateActive;frost.wantsLayer=YES;frost.layer.cornerRadius=28;
    frost.layer.masksToBounds=YES;frost.layer.borderWidth=1;frost.layer.borderColor=[NSColor colorWithWhite:1 alpha:.19].CGColor;
    help.contentView=frost;
    GuideCard *card=[[GuideCard alloc]initWithFrame:frost.bounds];
    pulp_Session demo={.fill=.73,.slope=.065};
    card.sample=render(&demo);[frost addSubview:card];
    NSButton *button=[NSButton buttonWithTitle:@"Got it" target:self action:@selector(dismissGuide:)];
    button.bordered=NO;button.frame=NSMakeRect(208,429,132,38);button.wantsLayer=YES;
    button.layer.backgroundColor=[NSColor colorWithSRGBRed:.99 green:.92 blue:.81 alpha:1].CGColor;
    button.layer.cornerRadius=19;
    button.attributedTitle=[[NSAttributedString alloc]initWithString:@"Got it" attributes:@{NSForegroundColorAttributeName:NSColor.blackColor,NSFontAttributeName:roundFace(16,NSFontWeightBold)}];
    [card addSubview:button];[help center];[help makeKeyAndOrderFront:nil];
}
-(void)dismissGuide:(id)sender{
    [prefs() setBool:YES forKey:@"guideSeen2"];[guidePanel orderOut:nil];guidePanel=nil;
    [self show:nil];[self invite];
}
