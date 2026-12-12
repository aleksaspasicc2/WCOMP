//* Header parsing, this file contains some weird shenainigans with
//* Windows(TM) executable files
//* God knows why they did it like this

const std = @import("std");

pub const COFFHeader = extern struct {
        Machine: u16,
        NumberOfSections: u16,
        TimeDateStamp: u32,
        PointerToSymbolTable: u32,
        NumberOfSymbols: u32,
        SizeOfOptionalHeader: u16,
        Characteristics: u16,
};
pub const OptionalHeader = extern struct {
        Magic: u16,
        MajorLinkerVersion: u8,
        MinorLinkerVersion: u8,
        SizeOfCode: u32,
        SizeOfInitializedData: u32,
        SizeOfUninitializedData: u32,
        AddressOfEntryPoint: u32,
        BaseOfCode:u32,
        ImageBase: u64,
        SectionAlignment: u32,
        FileAlignment: u32,
        MajorOperatingSystemVersion: u16,
        MinorOperatingSystemVersion: u16,
        MajorImageVersion: u16,
        MinorImageVersion: u16,
        MajorSubsystemVersion: u16,
        MinorSubsystemVersion: u16,
        Win32VersionValue: u32, // ! Reserved will be/must be 0
        SizeOfImage: u32,
        SizeOfHeaders: u32,
        CheckSum: u32,
        Subsystem: u16,
        DllCharacteristics: u16,
        SizeOfStackReserve: u64,
        SizeOfStackCommit: u64,
        SizeOfHeapReserve: u64,
        SizeOfHeapCommit: u64,
        LoaderFlags: u32,
        NumberOfRvaAndSizes: u32,
};

pub var coff: COFFHeader = undefined;
pub var opthd: OptionalHeader = undefined;

pub fn parseCOFF(slice: []u8) void {
        coff = std.mem.bytesToValue(COFFHeader, slice[0x40..][0..@sizeOf(COFFHeader)]);
}
pub fn parseOPTHD(slice: []u8) void {
        opthd = std.mem.bytesToValue(OptionalHeader, slice[0x40 + @sizeOf(COFFHeader)..][0..@sizeOf(OptionalHeader)]);
}