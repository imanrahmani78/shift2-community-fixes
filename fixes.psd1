@{
    # 'file inside the pack' = scale, edge sharpness (1.0 = soft, 1.8 = crisp icons)
    #   or 'buttons', scale   or 'text', edge steepness   or 'widths', width of the font picture
    Textures = @{
        menus = @{ 'MenuTextures.bff' = @{
            'gui\eac000.dds' = 4, 1.8;            'gui\consolebuttons000.dds' = 'buttons', 4
            'gui\font_block_gothic_16_distance.dds' = 'text', 1.5; 'gui\font_block_gothic_39_distance.dds' = 'text', 1.5
            'gui\regionflags000.dds' = 4, 1.5;    'gui\loadingsprites000.dds' = 4, 1.8
            'gui\upgradeicons000.dds' = 2, 1.4;   'gui\series_logos000.dds' = 2, 1.6
            'gui\carrenders000.dds' = 2, 1.4;     'gui\carrenders001.dds' = 2, 1.4
        } }
        # Each car's own dials are in Dir\GUI.bff. 'hudsize' draws the digital displays and race panels at 3x their size.
        hud = @{ 'Dir\GUI.bff' = @{
            'gui\hud\*_gauges.dds' = 2, 1.8;      'gui\display_*.dds' = 2, 1.8;     'gui\font_display_*.dds' = 4, 1.8;   'gui\font_hud_display01_medium.dds' = 4, 1.8
            'gui\hud_generic_01.dds' = 2, 1.8;    'gui\hud_nissan_r35_gt1.dds' = 2, 1.8; 'gui\hud_radical_sr3.dds' = 2, 1.8
            'gui\hud\_*\hud_defaults.xml' = 'hudsize', 3 }
        'IGPHASEHUD.bff' = @{
            'gui\hud_*_gauges.dds' = 4, 1.8;      'gui\font_display_*.dds' = 4, 1.8
            'gui\hud\hud_common.xml' = 'hudsize', 3; 'gui\hud\hud_defaults.xml' = 'hudsize', 3; 'gui\hud\_*\hud_defaults.xml' = 'hudsize', 3
            'gui\eac000.dds' = 4, 1.8;            'gui\hudsprites000.dds' = 4, 1.8
            'gui\font_block_gothic_16_distance.dds' = 'text', 1.5;     'gui\font_block_gothic_39_distance.dds' = 'text', 1.5
            'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024
            'gui\hudspritesstart000.dds' = 4, 1.8
            'gui\hud\hud_generic_gauges.dds' = 4, 1.8
            'gui\hud\nissan_gt-r\hud_nissan_gt-r_gauges.dds' = 4, 1.8
            'gui\hud\vw_scirocco\hud_vw_scirocco_gauges.dds' = 4, 1.8
            'gui\hudtelemetrysprite_circle_256.dds' = 4, 1.8
            'gui\hudtelemetrysprite_g_meter.dds' = 4, 1.8
            'gui\hudtelemetrysprites000.dds' = 4, 1.8
        } }
        # New Xbox buttons and sharper text in the remaining packs. MenuTextures, IGPHASEHUD and GUILOADINGTEXTURES hold copies too, see above and below.
        prompts = @{
            'BOOTFLOW.bff' = @{ 'cameras\cameraconfig.xml' = 'settings', 0; 'movies\nis_event.xml' = 'skipvideo', 0; 'gui\consolebuttons000.dds' = 'buttons', 2; 'gui\font_block_gothic_16_distance.dds' = 'text', 1.5; 'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024 }
            'MenuSetup.bff' = @{ 'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024 }
        }
        # Less blur, better reflections and mirrors. This pack also holds the in-race buttons and text.
        view = @{ 'IGPHASEACTIVATE.bff' = @{
                'cameras\cameraconfig.xml' = 'settings', 0; 'cameras\speeddepthoffield.xml' = 'settings', 0; 'cameras\collisionblur.xml' = 'settings', 0; 'render\viewsettings.xml' = 'settings', 0
                'gui\consolebuttons000.dds' = 'buttons', 2
                'gui\font_block_gothic_16_distance.dds' = 'text', 1.5;      'gui\font_block_gothic_39_distance.dds' = 'text', 1.5
                'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024 }
        }
        # Detailed car models stay visible further away
        cars = @{ 'Vehicles\vehiclespersistent.bff' = @{ 'vehicles\cars.lod' = 'cardetail', 0 } }
        # '*' means every picture in the pack.
        # GUICAREERPOSTERS is kept out of the default menuart pass; enlarged packs must keep each group under the game's 16 MB loading buffer (see docs/FORMAT.md).
        menuart = @{
            'GUITRACKLOGOS.bff' = @{ '*' = 3, 1.6 };         'GUITRACKMAPS_SMALL.bff' = @{ '*' = 3, 1.6 }
            'GUIMANUFACTURERLOGO_BIG.bff' = @{ '*' = 2, 1.6 }; 'GUIMANUFACTURERLOGOS.bff' = @{ '*' = 3, 1.6 }
            'GUITRACKIMAGESSELECTING.bff' = @{ '*' = 2, 1.3 }; 'GUIBADGES.bff' = @{ '*' = 3, 1.4 }
            'GUIGAMEMODEBANNERS.bff' = @{ '*' = 2, 1.3 };    'GUICARRENDERS.bff' = @{ '*' = 2, 1.4 }
            'GUIREWARDCARS.bff' = @{ '*' = 2, 1.4 };         'GUIWHEELRIMS.bff' = @{ '*' = 2, 1.4 }
            'GUIINSIGNIA.bff' = @{ '*' = 4, 1.8 };           'GUIRIVALINSIGNIA.bff' = @{ '*' = 4, 1.6 }
            'GUIREGIONALFLAGS.bff' = @{ '*' = 4, 1.5 };      'GUIVIDEOTHUMBNAILS.bff' = @{ '*' = 2, 1.3 }
            'GUILOADINGTEXTURES.bff' = @{ 'gui\consolebuttons000.dds' = 'buttons', 4; 'gui\loadingsprites000.dds' = 4, 1.8 }
        }
        effects = @{ 'IGPHASEFX.bff' = @{
            'effects\particles\textures\tyresmokeanim.dds' = 2, 1.1
            'effects\particles\textures\tyresmoke.dds' = 2, 1.1
            'effects\particles\textures\tyredust.dds' = 2, 1.1
            'effects\particles\textures\skidtarmac.dds' = 4, 1.2
            'effects\particles\textures\sparks.dds' = 4, 1.4
        } }
        # Extra options, not installed by default. Each has its own backup in work\options, taken from what is installed at that moment.
        colour = @{
            'BOOTPERSISTENT.bff' = @{ 'render\postprocessingfilters.xml' = 'colour', 0 }; 'BOOTSPLASH.bff' = @{ 'render\postprocessingfilters.xml' = 'colour', 0 }
            'IGPHASETEMP.bff' = @{ 'render\postprocessingfilters.xml' = 'colour', 0 } }
        sound = @{
            'BOOTFLOW.bff' = @{ 'audio\gameaudiosettings.xml' = 'settings', 0; 'audio\carsoundconfig.xml' = 'settings', 0 }
            'BOOTUPAUDIO.bff' = @{ 'audio\surfacesoundconfig.xml' = 'settings', 0 } }
        rivals = @{ 'BOOTPSA.bff' = @{ 'properties\adaptiveai.xml' = 'settings', 0; 'properties\reputation_scoring.xml' = 'settings', 0 } }
    }
    # Small pictures that the game also ships in a larger version. 
    # Score: use it only if the small one is found inside it. Whole: same artwork, use all of it. Otherwise the '*' scale applies.
    Larger = @{
        'GUITRACKIMAGESSELECTING.bff' = @{ From = 'GUITRACKIMAGESLOADING.bff'; Width = 620; Height = 700; Score = 0.97 }
        'GUIMANUFACTURERLOGOS.bff' = @{ From = 'GUIMANUFACTURERLOGO_BIG.bff'; Width = 256; Height = 256; Whole = $true }
    }
    # File lists in TOCFiles that must be updated with a part's packs
    Index = @{ hud = 'DirPaks.toc'; menuart = 'GuiPaks.toc' }
    # Xbox Series buttons: 'column,row' in the button sheet = icon in assets\xbox | colour | size within the cell
    Buttons = @{
        '0,0' = 'A|6CC24A|0.64';                '1,0' = 'B|F0483E|0.64';                '7,1' = 'X|3D9BF0|0.64';                '8,1' = 'Y|FFC22E|0.64'
        '2,0' = 'View|FFFFFF|0.64';             '6,1' = 'Menu|FFFFFF|0.64';             '3,0' = 'Left Bumper|FFFFFF|0.64';      '0,1' = 'Right Bumper|FFFFFF|0.64'
        '9,0' = 'Left Trigger|FFFFFF|0.64';     '5,1' = 'Right Trigger|FFFFFF|0.64';    '5,0' = 'Left Stick|FFFFFF|0.68';      '2,1' = 'Right Stick|FFFFFF|0.68'
        '6,0' = 'Left Stick Click|FFFFFF|0.68'; '4,1' = 'Right Stick Click|FFFFFF|0.68'
        '7,0' = 'Left Stick Left-Right|FFFFFF|0.736'; '8,0' = 'Left Stick Up-Down|FFFFFF|0.736'; '3,1' = 'Right Stick Up-Down|FFFFFF|0.736'
    }
    # The same Xbox buttons in the keyboard slots, which are the ones the PC menus draw
    BootButtons = @{
        '8,2' = 'A|6CC24A|0.64';           '5,2' = 'B|F0483E|0.64';            '1,4' = 'X|3D9BF0|0.64';             '3,4' = 'Y|FFC22E|0.64'
        '0,2' = 'View|FFFFFF|0.64';        '2,4' = 'Menu|FFFFFF|0.64';         '0,3' = 'Left Bumper|FFFFFF|0.64';   '8,3' = 'Right Bumper|FFFFFF|0.64'
        '2,3' = 'Left Trigger|FFFFFF|0.64'; '0,4' = 'Right Trigger|FFFFFF|0.64'; '6,3' = 'Right Stick|FFFFFF|0.68'
        '9,2' = 'Left Stick Click|FFFFFF|0.68'; '7,3' = 'Right Stick Click|FFFFFF|0.68'
    }
    # The PC menus always draw the keyboard slots. They hold Xbox buttons (above), and the matching keys go in the empty
    # rows at the bottom. The live tuner points the menus at those rows when the keyboard was used last.
    # 'slot' = 'cell for the key | icon in assets\keys | colour | size'
    Keys = @{
        '1,2' = '0,7|keyboard_arrow_down|FFFFFF|0.72';     '2,2' = '1,7|keyboard_arrow_left|FFFFFF|0.72'; '3,2' = '2,7|keyboard_arrow_right|FFFFFF|0.72'; '4,2' = '3,7|keyboard_arrow_up|FFFFFF|0.72'
        '5,2' = '4,7|keyboard_backspace_icon|FFFFFF|0.72'; '6,2' = '5,7|keyboard_s|FFFFFF|0.72';          '8,2' = '6,7|keyboard_return|FFFFFF|0.72';      '9,2' = '7,7|keyboard_t|FFFFFF|0.72'
        '0,3' = '8,7|keyboard_j|FFFFFF|0.72';              '1,3' = '9,7|keyboard_a|FFFFFF|0.72';          '2,3' = '0,8|keyboard_u|FFFFFF|0.72';           '6,3' = '1,8|numpad|FFFFFF|0.72'
        '7,3' = '2,8|keyboard_g|FFFFFF|0.72';              '8,3' = '3,8|keyboard_k|FFFFFF|0.72';          '9,3' = '4,8|keyboard_d|FFFFFF|0.72';           '0,4' = '5,8|keyboard_i|FFFFFF|0.72'
        '1,4' = '6,8|keyboard_f|FFFFFF|0.72';              '2,4' = '9,8|keyboard_shift_icon|FFFFFF|0.72'; '3,4' = '7,8|keyboard_r|FFFFFF|0.72';          '4,4' = '8,8|keyboard_w|FFFFFF|0.72'
    }
    # The tag the running game (1.02) gives each of those slots, so the live tuner only touches real button pictures
    KeyTags = @{
        '1,2' = 'D7A241F5'; '2,2' = 'FAF607D2'; '3,2' = '162465F5'; '4,2' = '8C4A802A'; '5,2' = '85A34635'; '8,2' = 'C9ACD1A5'; '9,2' = 'E43319CE'; '0,3' = 'DE304A32'
        '2,3' = '29D6521D'; '6,3' = '99FFC173'; '7,3' = '6E5796A8'; '8,3' = 'C37E4050'; '0,4' = '12FF0563'; '1,4' = '236449F7'; '2,4' = 'AF66114E'; '3,4' = '46794805'
    }
    Options = 'colour', 'sound', 'rivals', 'carfixes', 'driving'
    # Picture drawn before the HUD with the game's own 'greyscale + contrast' filter, which it never switches on.
    # Contrast: 0 = off, 0.82 = strongest the game uses (crushes shadows). Greyscale below 0 makes colours richer, -0.1 = 10%.
    Colour = @{ Contrast = '0.25'; Greyscale = '-0.10' }
    # Single values: '[<view name> > ]element@attribute' = new value. Original value in the comment.
    # '<name> : property' is for files that list <prop name=... data=...> under a named block.
    Settings = @{
        # Head movement in the helmet view, and full 6-face car reflections on all driving cameras. The normal cockpit view uses 0;0;1.5
        'cameras\cameraconfig.xml' = @{
            'HelmetCam : HeadPhysicsScale' = '0.8;0.1;1'      # 2;0.1;2.1 in races
            'BumperCam : EnvMapUpdatesPerFrame' = '6'         # 3   update all 6 reflection faces every frame
            'BonnetCam : EnvMapUpdatesPerFrame' = '6'         # 3
            'CockpitCam : EnvMapUpdatesPerFrame' = '6'        # 3
            'HelmetCam : EnvMapUpdatesPerFrame' = '6'         # 3
            'ChaseCam : EnvMapUpdatesPerFrame' = '6'          # 4
        }
        'cameras\speeddepthoffield.xml' = @{
            'MaxBlur@near_low' = '0.0'            # 0.75  blur near the car at speed
            'MaxBlur@near_high' = '0.0'           # 1.0
            'HelmetCam@MaxBlurNear' = '0.5'       # 2.0   helmet view, cockpit
            'HelmetCam@MaxBlurFar' = '0.25'       # 1.0   helmet view, beyond the corner
        }
        # Clearer engine in the helmet view, rivals easier to hear. The volumes go from 0 to 1; small steps, so nothing distorts.
        'audio\gameaudiosettings.xml' = @{
            'GameAudioSettings : HelmetCam_ParamEQ_Gain_dB' = '0'                # -2     the helmet cuts sounds around 6.8 kHz
            'GameAudioSettings : CarCategory_MaximumVolume' = '0.42'             # 0.378
            'GameAudioSettings : OpponentCarCategory_MaximumVolume' = '0.46'     # 0.38
        }
        'audio\carsoundconfig.xml' = @{
            'CarSoundConfig : MaxAIEngineSounds' = '6'        # 4         rival engines heard at once
            'CarSoundConfig : SurfacesReverb' = '0.3;0.1'     # 0.85;0.28 clearer road and kerb sound
            'CarSoundConfig : JetstreamReverb' = '0.5;0.5'    # 0;0
            'CarSoundConfig : WindReverb' = '0.5;0.5'         # 0;0
            'CarSoundConfig : SurfacesVolumeOverride' = '2.0' # 1
        }
        'audio\surfacesoundconfig.xml' = @{ 'SurfaceSoundConfig : Maximum_TyreLoadOverMass' = '1' }   # 5   clearer tyre feedback
        # Quick races award cash and XP, and replayed career races still earn XP
        'properties\reputation_scoring.xml' = @{
            'AwardSoloNonCareerCash@Value' = 'yes'            # no
            'AwardSoloNonCareerXP@Value' = 'yes'              # no
            'AwardCareerXPRepeatedly@Value' = 'yes'           # no
        }
        # The game moves the rivals' skill up or down depending on your result. 0 = your chosen difficulty stays as it is.
        'properties\adaptiveai.xml' = @{
            ' : Change first place 10+s' = '0'    # 6    won by more than 10 seconds
            ' : Change first place 3-9s' = '0'    # 3
            ' : Change first place 0-3s' = '0'    # 1
            ' : Change last place' = '0'          # -5
            ' : Change mid field place' = '0'     # -2
        }
        'cameras\collisionblur.xml' = @{ 'Blur@maxblur' = '1.0' }   # 4.0
        'render\viewsettings.xml' = @{
            'outsideEnvmap > range@value' = '400.0'          # 100   reflections on your car: distance in metres
            'outsideEnvmap > lod_scale@value' = '1.5'        # 3     lower = more detailed models
            'outsideEnvmap > lod_offset@value' = '5.0'       # 20
            'wetreflecttrack > lod_scale@value' = '1.0'      # 2     wet road
            'wetreflecttrack > lod_offset@value' = '5.0'     # 20
            'wetreflectcars > lod_scale@value' = '1.0'       # 2
            'wetreflectcars > lod_offset@value' = '5.0'      # 20
            'mirror > range@value' = '1000.0'                # 500
            'mirror > lod_scale@value' = '1.5'               # 4
            'mirror > lod_offset@value' = '5.0'              # 20
        }
    }
    # Distances in metres where cars switch to simpler models (A, B) and where parts disappear (C). Never lowers an original value.
    CarDetail = @{ LODA = 100; LODB = 200; LODC = 300 }      # original: about 10, 60 and 30-500
    CarDetailOther = @{ LODA = 30; LODB = 60; LODC = 100 }   # small parts, original: 3, 14, 25
    # Cars that still use the 'box influence' collision setting (FeelerFlags=1), which makes cars stick together on contact.
    # The other 81 cars already use 0. Found by the Unofficial Community Patch.
    Contact = 'AC_Cobra_427', 'Alpina_B6_GT3', 'Aston_Martin_DBR9', 'Aston_Martin_DBRS9', 'AUDI_R8', 'AUDI_R8_LMS', 'AUDI_RS4', 'Audi_S4', 'Bentley_Continental',
        'BMW_Z4_GT3', 'CAMARO', 'CAMARO_DP', 'CHEVROLET_C6Z06', 'Chevrolet_Corvette_1967', 'Chevrolet_Corvette_C6R_GT1', 'Chevrolet_Corvette_GT3',
        'Dodge_Challenger_RT_1971', 'DODGE_CHALLENGER_SRT8', 'DODGE_CHARGER_RT_69', 'dodge_vipersrt10', 'ford_gt', 'Ford_GT_GT1', 'Ford_GT_GT3',
        'Ford_Mustang_2010', 'Ford_Mustang_FALKEN', 'Ford_Mustang_RTRX', 'Lamborghini_Gallardo_GT3', 'Lexus_LFA', 'Maserati_MC12', 'Mazda_RX7_FC_Rival',
        'Mercedes_SL65', 'Mercedes_SLR722', 'MERCEDES_SLR_MOSS', 'Mercedes_SLS', 'Nissan_GT-R_GT1', 'Nissan_GTR', 'Nissan_GTR_Dday', 'Nissan_GTR_SPECV',
        'Nissan_GTR_SPECV_Rival', 'Scion_tC_TeamNFS', 'SHELBY_GT500_67', 'SHELBY_TERLINGUA'
    # Tyre smoke. The cockpit version is left alone so smoke never blocks the view.
    Smoke = @{
        Pack = 'IGPHASEFX.bff'
        Files = 'tyresmokeai.psx', 'tyresmokedrift.psx', 'tyresmokedriftlocal.psx', 'tyresmokeplayer.psx', 'tyresmokeracelocal.psx', 'tyresmokewheelarch.psx'
        MaxParticles = 1.5; EmitRate = 1.4; Life = 1.3; Opacity = 1.25
    }
    # Gamepad presets (Custom + all 4 Xbox defaults) and keyboard dampening fix
    ControllerFiles = 'ControllerDefaults\PC\vehicleset_pc_custom_pad.xml',
        'ControllerDefaults\PC\vehicleset_pc_xinput_default.xml',
        'ControllerDefaults\PC\vehicleset_pc_xinput_analog.xml',
        'ControllerDefaults\PC\vehicleset_pc_xinput_classic.xml',
        'ControllerDefaults\PC\vehicleset_pc_xinput_drag.xml'
    KeyboardFile = 'ControllerDefaults\PC\vehicleset_pc_mousekeyboard.xml'
    Controller = @{ DampeningEnabled = '0'; SpeedSensitiveSteering = '0.600000'; TurnDeadzone = '0.100000'; TurnSensitivity = '0.450000'; ThrottleDeadzone = '0.050000'; BrakeDeadzone = '0.050000' }
}
