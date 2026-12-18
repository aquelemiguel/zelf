const std = @import("std");
const ps5 = @import("ps5");

pub fn main() !void {
    const now = std.time.epoch.EpochSeconds{
        .secs = try ps5.time.unixSeconds(),
    };

    const year_day = now.getEpochDay().calculateYearDay();
    const month_day = year_day.calculateMonthDay();
    const time_of_day = now.getDaySeconds();

    try ps5.notify("zelf: it's {d:0>2}/{d:0>2}/{d:0>4} {d:0>2}:{d:0>2}:{d:0>2}", .{
        month_day.day_index + 1,
        @backingInt(month_day.month),
        year_day.year,
        time_of_day.getHoursIntoDay(),
        time_of_day.getMinutesIntoHour(),
        time_of_day.getSecondsIntoMinute(),
    });
}
