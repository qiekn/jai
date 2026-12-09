#import "Basic";
#import "Print_Vars";

// cast(s32) x
// cast(s32, x)
// x.(s32)

main :: () {
    i: u8 = 1;

    x := cast(s32) i   << 8; // 0
    y := (cast(s32) i) << 8; // 255
    z := cast(s32, i)  << 8; // 255
    w := i.(s32)       << 8; // 255

    print_vars(x, y, z, w);

    a := cast(s32) i   - 8; // -7
    b := (cast(s32) i) - 8; // -7

    print_vars(a, b);
}
