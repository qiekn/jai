#import "Basic";
#import "Print_Vars";

main :: () {
    My_Array :: struct(COUNT: int, TYPE: Type) {
        count := COUNT;
        data  : [COUNT] TYPE;
    }

    for_expansion :: (array: *My_Array, body : Code, flags: For_Flags) #expand {
        for *=cast(bool)(flags & .POINTER), <=cast(bool)(flags & .REVERSE) value, index : array.data {
            `it := value;
            `it_index := index;

            #insert body;
        }
    }

    hello :: (array: *My_Array, body : Code, flags: For_Flags) #expand {
        for *=cast(bool)(flags & .POINTER), <=cast(bool)(flags & .REVERSE) value, index : array.data {
            `it := value;
            `it_index := index;

            if it_index & 1 continue;

            #insert body;
        }
    }


    my_array : My_Array(10, string);

    // assign
    for * item : my_array {
        item.* = tprint("%", it_index);
    }

    // print
    for :hello value, index : my_array {
        print("array[%]=%\n", index, value);
    }
}
