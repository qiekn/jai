#import "Basic";

main :: () {
    outer := true;
    inner := true;

    count : int;
    while x := true {
        log("hello....................");
        log("hello....................");
        log("hello....................");
        log("hello....................");
        while inner {
            count += 1;
            log("%", count);
            sleep_milliseconds(500);

            if count == 10 break x;
        }
    }
}
