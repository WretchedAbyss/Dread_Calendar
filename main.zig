const std = @import("std");

fn isLeapYear(y: i32) bool {
    return (@mod(y, 4) == 0 and @mod(y, 100) != 0) or (@mod(y, 400) == 0);
}
fn getWeekdayName(day_num: u3) []const u8 {
    const names = [_][]const u8{
        "Sunday", "Monday", "Tuesday", "Wednesday",
        "Thursday", "Friday", "Saturday",
    };
    return names[day_num];
}


pub fn getGregorian (allocator: std.mem.Allocator) ![]u8 {
    const now = std.time.timestamp();
    const est_offset_secs: i64 = -5 * 3600;
    const local_timestamp: i64 = @as(i64, now) + est_offset_secs;
    const epoch_secs = std.time.epoch.EpochSeconds{
        .secs = @as(u64, @intCast(local_timestamp)),
    };
    const epoch_day = epoch_secs.getEpochDay();
    const year_day = epoch_day.calculateYearDay();
    const month_day = year_day.calculateMonthDay();
    const weekday_num: u3 = @intCast((epoch_day.day + 4) % 7);
    const weekday_name = getWeekdayName(weekday_num);

    return std.fmt.allocPrint(allocator,
        "{d}-{d:0>2}-{d:0>2} {s}",
        .{
            year_day.year,
            @intFromEnum(month_day.month),
            month_day.day_index + 1,
            weekday_name,
        }

    );
}
pub fn getInternationalFixed(allocator: std.mem.Allocator) ![]u8 {
    const now = std.time.timestamp();
    const est_offset_secs: i64 = -5 * 3600;
    const local_timestamp: i64 = @as(i64, now) + est_offset_secs;
    const epoch_secs = std.time.epoch.EpochSeconds{ .secs = @as(u64, @intCast(local_timestamp)) };
    const epoch_day = epoch_secs.getEpochDay();
//    const days_since_1970 = epoch_day.day; // days since 1970-01-01 (Gregorian)

   // const is_leap = isLeapYear(year);

    const year_day_struct = epoch_day.calculateYearDay();
    const year: i32 = year_day_struct.year;
    const day_of_year: u32 = year_day_struct.day + 1;  // 1 = Jan 1, up to 365/366

    const is_leap = isLeapYear(year);

    var weekday_name: []const u8 = "";

    if (day_of_year == 365) {
        weekday_name = "Holiday";
        return std.fmt.allocPrint(allocator, "{d}-YearDay {s}", .{year, weekday_name});
    }
    if (day_of_year == 366) {
        if (is_leap) {
            weekday_name = "Holiday";
            return std.fmt.allocPrint(allocator, "{d}-LeapDay {s}", .{year, weekday_name});
        } else {
            weekday_name = "Holiday"; // Or "invalid"
            return std.fmt.allocPrint(allocator, "{d}-invalid {s}", .{year, weekday_name});
        }
    }

    // Normal days 1–364 map directly to the 13 × 28 grid
    const ifc_day_index = day_of_year - 1;  // 0..363
    const month_index: u32 = @divFloor(ifc_day_index, 28);
    const day_in_month: u32 = @rem(ifc_day_index, 28) + 1;

    const weekday_num: u3 = @intCast((day_in_month - 1) % 7);
    weekday_name = getWeekdayName(weekday_num);

    const months = [_][]const u8{
        "January", "February", "March", "April", "May", "June",
        "Sol", "July", "August", "September", "October", "November", "December",
    };
    const month_name = months[month_index];

    const month_num: u32 = if (month_index < 6)
        month_index + 1
    else if (month_index == 6)
        13
    else
        month_index;
    std.debug.print("Formatting: year={d}, month_num={d}, day_in_month={d}, month_name={s}\n", .{year, month_num, day_in_month, month_name});
    return std.fmt.allocPrint(allocator, "{d}-{d:0>2}-{d:0>2} ({s}) {s}", .{year, month_num, day_in_month, month_name, weekday_name});
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    const Gregorian_date_str = try getGregorian(allocator);
    defer allocator.free(Gregorian_date_str);
    const InternationalFixed_date_str = try getInternationalFixed(allocator);
    defer allocator.free(InternationalFixed_date_str);

    std.debug.print("Gregorian_Date: {s}\n", .{Gregorian_date_str});
    std.debug.print("International_Fixed_Calender: {s}\n", .{InternationalFixed_date_str});

}
