#import "Basic";

Data :: struct(count : int, type : Type) {
    values : [count] type;
}

for_expansion :: (using data : *$T/Data, body : Code, flags : For_Flags, iterators: Scope, body_scope: Scope) #expand {
    if (flags & .REVERSE) {
        log_error("Reverse for loop not supported yet!");
        return;
    }

    for value, i : values {
        #if (flags & .POINTER) {
            it := *values[i];
        } else {
            it := value;
        }

        it_index := i;

        #scope_bind(iterators)(it, it_index);
        #insert,scope(body_scope) body;
    }
}

main :: () {
    data : Data(10, string);

    for * data it.* = tprint("cowabunga_%", it_index);
    for data print("[%] (%)\n", it_index, it);
}
