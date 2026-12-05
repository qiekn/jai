#import "Basic";

StaticFor :: ($begin: int, $end: int, body: Code, $iteration := 0) #expand {
    #if begin <= end {
        it_index :: iteration;
        it :: begin;

        iterators :: #scope_make(#scope_parent(body));

        #scope_bind(iterators)(it, it_index);
        #insert,scope(iterators) body;

        StaticFor(begin+1, end, body, iteration+1);
    }
}

StaticForEach :: ($iterable: $T, body: Code, $iteration := 0) #expand {
    #if iteration < iterable.count {
        it_index :: iteration;
        it :: iterable[it_index];
        it_scope :: #scope_make(#scope_parent(body));
        #scope_bind(it_scope)(it, it_index);
        #insert,scope(it_scope) body;
        StaticForEach(iterable, body, iteration + 1);
    }
}

main :: () {
    things :: int.[ 1, 2, 3, 4, 5 ];

    StaticFor(0, things.count-1, #code {
        print("%: %\n", it_index, things[it]);
    });

    print("\n");

    StaticForEach(things, #code {
        print("%: %\n", it_index, it);
    });
}
