#import "Basic";

Alpha :: (c1 := #scope_caller) #expand {
    value := 19;
    Beta(c1);
}

Beta :: (c1: Scope, c2 := #scope_caller) #expand {
    result := c1.value + c2.value;
    print("Result is %\n", result);
}

main :: () {
    value := 23;
    Alpha();
}
