// Playback follows the session phase. Preview buttons only use local assets.
-(AVAudioPlayer *)playerFor:(NSString *)name{
    NSURL *url=[NSBundle.mainBundle URLForResource:name withExtension:@"m4a"];
    if(!url)return nil;
    return [[AVAudioPlayer alloc]initWithContentsOfURL:url error:nil];
}
-(void)cue:(NSString *)name{
    if([prefs() boolForKey:@"mute"])return;
    [cuePlayer stop];
    cuePlayer=[self playerFor:name];
    cuePlayer.volume=[prefs() floatForKey:@"cueVolume"];
    [cuePlayer play];
}
-(void)beep:(BOOL)done{
    if(![prefs() boolForKey:@"silent"])[self cue:done?@"Finish":@"Start"];
}
-(void)preview:(NSMenuItem *)item{
    if([prefs() boolForKey:@"mute"]){NSBeep();return;}
    [self cue:item.representedObject];
}
-(void)previewNoise:(NSMenuItem *)item{
    [noisePreview stop];noisePreview=nil;
    if([prefs() boolForKey:@"mute"]||[prefs() floatForKey:@"volume"]<=0){
        NSBeep();return;
    }
    noisePreview=[self playerFor:item.representedObject];
    noisePreview.volume=[prefs() floatForKey:@"volume"];
    [noisePreview play];
}
-(void)cueVolume:(NSSlider *)sender{
    [prefs() setFloat:sender.floatValue forKey:@"cueVolume"];
    cuePlayer.volume=[prefs() boolForKey:@"mute"]?0:sender.floatValue;
}
-(void)source:(NSMenuItem *)item{
    [prefs() setInteger:item.tag forKey:@"source"];
    [prefs() setBool:item.tag!=0 forKey:@"radio"];
    [self syncAudio];
}
-(void)syncAudio{
    self.needsDisplay=YES;
    [noisePreview stop];noisePreview=nil;
    BOOL mute=[prefs() boolForKey:@"mute"];
    float volume=mute?0:[prefs() floatForKey:@"volume"];
    cuePlayer.volume=mute?0:[prefs() floatForKey:@"cueVolume"];
    NSInteger choice=[prefs() integerForKey:@"source"];
    if(state.phase!=1||state.rest||![prefs() boolForKey:@"radio"]||volume<=0)choice=0;
    if(choice!=1){[radio pause];radio=nil;}
    if(choice!=playingSource){[noise stop];noise=nil;playingSource=choice;}
    if(choice==1){
        NSString *url=[prefs() stringForKey:@"stream"];
        if(radio.currentItem.status==AVPlayerItemStatusFailed)radio=nil;
        if(!radio)radio=[AVPlayer playerWithURL:[NSURL URLWithString:url.length?url:defaultStation]];
        radio.volume=volume;[radio play];
    }else if(choice>=2){
        if(!noise){
            noise=[self playerFor:choice==2?@"White":@"Brown"];
            noise.numberOfLoops=-1;
        }
        noise.volume=volume;
        if(!noise.playing && ![noise play]){
            noise=nil;playingSource=0;
            NSBeep();
        }
    }
}
-(void)durations:(id)sender{
    NSAlert *alert=[NSAlert new];
    alert.messageText=@"Focus & breaks";
    alert.informativeText=@"Enter minutes or m:ss. Changes apply to the next session.";
    NSStackView *form=[NSStackView new];
    form.orientation=NSUserInterfaceLayoutOrientationVertical;
    form.spacing=10;
    NSArray *names=@[@"Focus",@"Short break",@"Long break",@"Long break every"];
    NSArray *keys=@[@"focusSeconds",@"shortSeconds",@"longSeconds",@"frequency"];
    NSMutableArray *fields=[NSMutableArray new];
    for(int i=0;i<4;i++){
        NSInteger n=[prefs() integerForKey:keys[i]];
        NSTextField *field=[NSTextField textFieldWithString:i==3?@(n).stringValue:digits(n)];
        field.font=roundFace(16,NSFontWeightMedium);
        [field.widthAnchor constraintEqualToConstant:110].active=YES;
        NSTextField *label=[NSTextField labelWithString:names[i]];
        [label.widthAnchor constraintEqualToConstant:144].active=YES;
        [form addArrangedSubview:[NSStackView stackViewWithViews:@[label,field]]];
        [fields addObject:field];
    }
    NSButton *autoStart=[NSButton checkboxWithTitle:@"Auto-start next focus after breaks" target:nil action:NULL];
    autoStart.state=[prefs() boolForKey:@"autoFocus"];
    [form addArrangedSubview:autoStart];
    form.frame=NSMakeRect(0,0,290,180);
    alert.accessoryView=form;
    [alert addButtonWithTitle:@"Save"];[alert addButtonWithTitle:@"Cancel"];
    alert.window.initialFirstResponder=fields.firstObject;
    [NSApp activateIgnoringOtherApps:YES];
#ifdef SMOKE
    [fields[0] setStringValue:@"45"];
    [fields[1] setStringValue:@"7"];
    [fields[2] setStringValue:@"20"];
    [fields[3] setStringValue:@"3"];
    autoStart.state=YES;

    [self performSelector:@selector(acceptSettings:) withObject:alert afterDelay:.12 inModes:@[NSModalPanelRunLoopMode]];
#endif
    while([alert runModal]==NSAlertFirstButtonReturn){
        NSInteger values[4];
        BOOL valid=YES;
        for(int i=0;i<4;i++){
            NSString *raw=[fields[i] stringValue];
            NSData *data=[raw dataUsingEncoding:NSUTF8StringEncoding];
            values[i]=pulp_parse(data.bytes,data.length);
            if(i==3)values[i]=[raw containsString:@":"]?0:values[i]/60;
            if(values[i]<1||(i==3&&values[i]>99)){valid=NO;break;}
        }
        if(!valid){alert.informativeText=@"Use 0:01 through 9:59:59 and a count from 1 to 99.";continue;}
        for(int i=0;i<4;i++)[prefs() setInteger:values[i] forKey:keys[i]];
        [prefs() setBool:autoStart.state forKey:@"autoFocus"];
        [self loadSchedule];
        if(state.phase==0)[self reset:nil];
        return;
    }
}
#ifdef SMOKE
-(void)acceptSettings:(NSAlert *)a{[a.buttons.firstObject performClick:nil];}
#endif
-(void)loadSchedule{
    state.focus=[prefs() integerForKey:@"focusSeconds"];
    state.short_break=[prefs() integerForKey:@"shortSeconds"];
    state.long_break=[prefs() integerForKey:@"longSeconds"];
    state.every=[prefs() integerForKey:@"frequency"];
    state.automatic=[prefs() boolForKey:@"autoFocus"];
    state.completed=[prefs() integerForKey:@"completed"]%state.every;
}
