/*
    Here's a simple example of how you could rename iterators in a regular macro as if it were a for_expansion.
    This takes advantage fo the fact that we can just generate and insert code for a #scope_bind in the macro itself, based on the parameters specified by the user.

    One could rewrite this to generate Code rather than a string, but this should suffice for a basic demonstration of the idea.
    For my own purposes, I would be tempted to use an untyped array literal for the list of iterator names in order to make the calling code cleaner, but perhaps that would also bloat compile times a bit. (I dunno, I haven't benchamrked it.)

    This method does create additional variables in the macro's scope, since it accomplishes the rename by just creating a new declaraiton with the same values as the default-named iterator.
    This approach sorta works, but it introduces a few issues as well:
    - It could add additional performance overhead if the value being copied is a struct or array of large size.
    - Because the rename introduces a second declaration, we can't use it as the target of a break, continue, or remove statement.

    An ideal solution would allow one you just get the iterator renames and then provide some kind of remapping on the name when binding the iterator, sort of like using,map().
    Perhaps something like the following:
    #scope_bind(iterators)(it=iterator_names[0], it_index=iterator_names[1]);
    where iterator names is a constant [] string as in the example above (so the RHS of the binding 'assignment' is just a constant string).

    A solution like this would remove some of the need for additional compiler magic in the for_expansion case, 
    since the compiler could just hand over the iterator names and let the user code match the names accordingly.
*/

Iterate_Macro :: ($iterator_names: [] string, num_iterations: int, body: Code, loc := #caller_location) #expand {
    iterators :: #scope_make(#scope_parent(body));
    user :: #scope_make(iterators);

    for it_index: 0..num_iterations-1 {
        it := it_index * it_index + 1;
        #insert #run generate_iterator_bindings(["it", "it_index"], iterator_names);
        #insert,scope(user) body;
    }
}

generate_iterator_bindings :: (default_names: [] string, user_names: [] string, loc := #caller_location) -> string #compile_time {
    push_allocator(temp);

    if user_names.count > default_names.count {
        error_message := tprint("Too many iterator names! User provided %, but only % are supported.", user_names.count, default_names.count);
        compiler_report(error_message, loc);
        return "";
    }

    builder: String_Builder;

    for user_name, index: user_names {
        default_name := default_names[index];
        if user_name != default_name {
            print(*builder, "% := %;\n", user_name, default_name);
        }
    }

    append(*builder, "#scope_bind(iterators)(");
    for name, index: default_names {
        if index != 0 {
            append(*builder, ", ");
        }
        if index < user_names.count {
            append(*builder, user_names[index]);
        } else {
            append(*builder, default_names[index]);
        }
    }
    append(*builder, ");\n");
    return builder_to_string(*builder);
}

main :: () {
    name := "Humperdinck";

    Iterate_Macro(["value, index"], 8, #code {
        print("[%] value %, name '%'\n", index, value, name); 
    });
}

#import "Basic";
#import "Compiler";

