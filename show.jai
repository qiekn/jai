//
// A tiny directory tree viewer written in Jai. Like tree command.
//
// Inspired by Hayyoth (https://www.youtube.com/watch?v=tiMHtc6l7xM)

Data :: struct {
    depth := 0;
}

File :: struct {
    name : string;
    index : int;
    depth : int;

    is_directory : bool;
    sub_files : [..] File;
}

data : Data;
root : File;

total_dirs  : int; // count
total_files : int; // count

current_dir : *[..] File;

IGNORE_FILES := string.[
    ".build", "build", ".cache",
    ".git",
    ".refs",
];

main :: () {
    args := get_command_line_arguments();

    root.name = ifx args.count == 1 then "." else args[1];

    if args.count > 2 {
        log_error("Usage: show filename");
        return;
    }

    if !is_directory(root.name) {
        log_error("You need to provide a directory!");
        return;
    }

    root.is_directory = true;
    root.depth = -1;
    current_dir = *root.sub_files;

    visit_files(root.name, false, *data, visitor, visit_directories=true);

    print("%\n", root.name);
    print_tree(root, root.sub_files.count);

    print("\n% directories, % files\n", total_dirs+1, total_files-total_dirs);
}

// Callback procedure for 'visit_files'. Runs each time a new file is visited.
visitor :: (info: *File_Visit_Info, data: *Data) {
    file : File;
    file.name  = info.short_name;
    file.index = current_dir.count;
    file.depth = data.depth + 1;

    for IGNORE_FILES if equal(file.name, it) return;

    total_files += 1;

    if info.is_directory {
        file.is_directory = true;
        total_dirs += 1;

        new_data : Data;
        new_data.depth = data.depth + 1;

        old_dir := current_dir;
        current_dir = *file.sub_files;

        // Recursive
        visit_files(info.full_name, false, *new_data, visitor, visit_directories=true);

        current_dir = old_dir;
    }

    array_add(current_dir, file);
}

print_tree :: (using file : File, current_dir_count : int, prefix : string = "") {
    // Print previous indent
    print(prefix);
    subfile_prefix : string;

    if depth >= 0 {
        // Print current indente
        if index == current_dir_count-1 then print("└── ");
        else print("├── ");

        // Print name
        print("%\n", name);

        // Print sub files
        text := ifx index == current_dir_count-1 then "    " else "│   ";
        subfile_prefix = tprint("%%", prefix, text);
    }

    for sub_file : sub_files {
        print_tree(sub_file, file.sub_files.count, subfile_prefix);
    }
}

#import "Basic";
#import "String";
#import "File_Utilities";
