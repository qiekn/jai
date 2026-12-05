#import "Basic";

My_Array :: struct(count_x : int, count_y : int, data_type : Type) {
    data: [count_y][count_x] data_type;
}

Grid_Pos :: struct {
    x, y : int;
}

llll :: (array : *My_Array, body : Code, flags : For_Flags) #expand {
    reverse :: cast(bool)(flags & .REVERSE);

    for <=reverse y: 0..array.count_y-1 {
        for <=reverse x: 0..array.count_x-1 {
            index := y * array.count_x + x;
            `it_index := index;
            `it_pos := Grid_Pos.{x, y};

            #if (flags & .POINTER) `it := *array.data[x][y];
            else `it := array.data[x][y];

            #insert(break=break y) body;
        }
    }
}

main :: () {
    my_array : My_Array(5, 5, int);

    print("type: %\n", my_array.data_type);
    for * :llll my_array {
        it.* = it_index;
    }

    for < :llll my_array {
        using it_pos;
        print("(%, %) = %\n", x, y, it);
    }
}
