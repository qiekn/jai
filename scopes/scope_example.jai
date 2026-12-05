#import "Basic";

Iterate_Macro :: (count : int, body : Code) #expand {
    iterator :: #scope_make(#scope_parent(body));

    user :: #scope_make(iterator);

    for i : 0..count-1 {
        x := 3;
        y := 4;
        index := i;
        value := i * i;

        #scope_bind(iterator)(index, value, x, y);
        #insert,scope(user) body;
    }
}

main :: () {
    Iterate_Macro(10, #code {
        x, y := -1;
        print("[%] %, (%, %)\n", index, value, x, y);
    });
}
