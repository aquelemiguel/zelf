extern "c" fn kernel_get_fw_version() u32;

pub const Version = struct {
    raw: u32,
    major: u8,
    minor: u8,
    patch: u8,
    build: u8,

    pub fn get() @This() {
        const raw = kernel_get_fw_version();

        return .{
            .raw = raw,
            .major = fromBcd(@truncate(raw >> 24)),
            .minor = fromBcd(@truncate(raw >> 16)),
            .patch = fromBcd(@truncate(raw >> 8)),
            .build = fromBcd(@truncate(raw)),
        };
    }
};

fn fromBcd(b: u8) u8 {
    return (b >> 4) * 10 + (b & 0xf);
}
fn toBcd(n: u8) u8 {
    return (n / 10) << 4 | (n % 10);
}
