#import "Basic";

#run set_x_value();
#no_reset x : int;

main :: () {
    print("x is %", x);
}

set_x_value :: () {
    // Jails compiles the program with the Jai compiler every time you save a
    // file, so it can show you errors. But since we create_window here.
    // Disable it here.
    #if #exists(JAILS_DIAGNOSTICS_BUILD) return;

    #import "Window_Creation";
    #import "Math";
    #import "Input";
    #import "Simp";
    #import "GetRect";

    window_x, window_y : int;
    window_width  : s32 = 700;
    window_height : s32 = 700;


    #if OS == .WINDOWS {
        #import "Windows";
        SetProcessDPIAware();
        // Windows is very bad at thread-switching by default unless you do this. Sad.
        timeBeginPeriod(1);

        screen_width  := GetSystemMetrics(SM_CXSCREEN);
        screen_height := GetSystemMetrics(SM_CYSCREEN);
        print("Screen: % x %\n", screen_width, screen_height);

        window_x = cast(int, (screen_width  - window_width)  * 0.5);
        window_y = cast(int, (screen_height - window_height) * 0.5);
    }


    my_window := create_window(window_width, window_height, "Hello, Mr. Compiler!", window_x, window_y);
    set_render_target(my_window);
    ui_init();

    // init my fonts
    my_font : *Dynamic_Font;
    pixel_height := window_height / 24;
    my_font = get_font_at_size(".", "OpenSans-SemiBoldItalic.ttf", pixel_height);
    assert(my_font != null);

    current_time : float64;
    last\  _time : float64;
    delta\ _time : float;

    current_theme: s32 = xx Default_Themes.Default;
    my_theme: Overall_Theme;  // This gets filled out by calling the Theme_Proc for current_theme.

    quit := false;
    while !quit {
        current_time = seconds_since_init();
        delta_time := cast(float)(current_time - last_time);
        Clamp(*delta_time, 0, 0.1);
        last_time = current_time;

        update_window_events();
        ui_per_frame_update(my_window, window_width, window_height, current_time);
        for events_this_frame {
            getrect_handle_event(it);
            if it.type == .QUIT then quit = true;
        }

        // 'k' is some resolution-adjusting unit of distance. Right now it is
        // 1/10 of the screen height, so, 108 pixels at 1920x1080.
        k := window_height * .1;

        // Draw one frame
        {
            clear_render_target(0.02, 0.15, 0.15, 1);
            slider_theme := my_theme.slider_theme;
            slider_theme.foreground.font = my_font;

            r : Rect; {
                w := 7*k;
                h := my_font.character_height*1.35;

                x := (window_width - w) / 2;
                y := (window_height - h) / 2; 
                r = get_rect(x, y, w, h);
            }
            slider(r, *x, 0, 100, 10, *slider_theme, "x = ");
        }

        reset_temporary_storage();
        sleep_milliseconds(10);

        swap_buffers(my_window);
    }
}
