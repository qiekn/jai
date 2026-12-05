#import "Basic";

O :: struct {}

operator / :: (a: O, b: O) -> string {
    return "\%";
}

main :: () {
    o : O;
    print(o/o);
}
