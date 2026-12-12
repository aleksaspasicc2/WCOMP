
pub const std = @import("std");
pub const buildVersion: [:0]const u8 = "0.0.1BUILDING";

pub var fileLoaded: bool = false;

pub fn fileExists(name: []const u8, dir: std.Io.Dir, io: std.Io) !bool{
        dir.access(io, name, .{}) catch |err| {
                std.log.err("File does not exist {}\nMake sure you only typed the name of the executable and that the executable is inside the bin/ directory!\n", .{err});
                return err;
        };
        return true;
}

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

        std.debug.print("Preliminary check passed. Doing through executable check.\n", .{});

        const io = init.io;
        const execDir = std.Io.Dir.cwd().openDir(io, "./bin/", .{}) catch {
                std.debug.print("Did you remove the \"bin/\" directory?\nReturn it please!\nAlso make sure your executable is inside it to avoid more errors :) !\n", .{});
                return;
        };
        defer execDir.close(io);
        const exists = try fileExists(executablePath, execDir, io);
        if (!exists) return;
        const executable = execDir.openFile(io, executablePath, .{.mode = .read_only}) catch |err| {
                std.log.err("Failed to open file {}\n", .{err});
                return;
        };
        defer executable.close(io);
        var tmp: [4096]u8 = undefined;
        var rbuf: [4096]u8 = undefined;

        var reader = executable.reader(io, &rbuf);
        const size = try reader.interface.readSliceShort(&tmp);
        if (size <= 0) {
                std.log.err("File empty, or reader.interface.readSliceShort(&tmp) returned a negative value\n", .{});
                return error.ReaderReturnedNULL;
        }
        const content = tmp[0..size];
        if (!std.mem.eql(u8, content[0..2], "MZ")) {
                std.log.err("Failed to verify the integrity of the file signature\nAsk the distributor for a new copy.\n", .{});
                return error.MZSigNotFound;
        }
        std.debug.print("Successfully verified the integrity of the file signature\nPre-final check passed. Going forward with parsing\n", .{});
        
        if(!std.mem.eql(u8, content[0x3C..0x40],"PE\x00\x00")) {
                std.log.err("Failed to verify the integrity of the PE header signature\nAsk the distributor for an new copy.\n", .{});
                return error.PESigNotFound;
        }

        
}
