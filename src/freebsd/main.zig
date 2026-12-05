
pub const std = @import("std");
pub const buildVersion: [:0]const u8 = "0.0.1BUILDING";

pub var fileLoaded: bool = false;

pub fn main(init: std.process.Init) !void {
        const arena = init.arena.allocator();
        const args = try init.minimal.args.toSlice(arena);

        if (args.len < 2) {
                std.debug.print("usage:\n-h  /  --help => prints the help menu (this)\n\n-v  /  --version => outputs the current version of the program\n\n-f  /  --attach-file <file> => attaches an executable to run\n", .{});
                return;
        }

        var executablePath: []const u8 = "";

        var i: usize = 1;
        while (i < args.len) : (i += 1) {
                const argument = args[i];

                if (std.mem.eql(u8, argument, "-h") or std.mem.eql(u8, argument, "--help")) {
                        std.debug.print("usage:\n-h  /  --help => prints the help menu (this)\n\n-v  /  --version => outputs the current version of the program\n\n-f  /  --attach-file <file> => attaches an executable to run\n", .{});
                } else if (std.mem.eql(u8, argument, "-v") or std.mem.eql(u8, argument, "--version")) {
                        std.debug.print("{s}\n", .{buildVersion});
                } else if (std.mem.eql(u8, argument, "-f") or std.mem.eql(u8, argument, "--attach-file")) {
                        if (fileLoaded) {
                                std.debug.print("Only one -f  /  --attach-file argument is allowed.\n", .{});
                                continue;
                        }

                        fileLoaded = true;

                        if (i + 1 >= args.len or args[i + 1].len == 0 or args[i + 1][0] == '-') {
                                std.debug.print("Missing file argument!\n", .{});
                                continue;
                        }

                        executablePath = args[i + 1];
                        i += 1;
                } else {
                        std.debug.print("Unknown argument: {s}\nUse -h  /  --help for usage.\n", .{argument});
                        continue;
                }
        }

        if (fileLoaded and executablePath.len > 0) {
                if (!std.mem.eql(u8, executablePath[executablePath.len - 3..], "exe")) { std.debug.print("Enter a valid executable file!\n", .{}); return;}
                std.debug.print("Attached file: {s}\n", .{executablePath});
        }
}
