const std = @import("std");

const Operator = enum { Add, Subtract, Multiply, Divide };

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    // setup stdout
    var stdout_buf: [1024]u8 = undefined;
    var stdout_file = std.Io.File.stdout();
    var stdout_writer = stdout_file.writer(io, &stdout_buf);
    const stdout = &stdout_writer.interface;

    // setup stdin
    var stdin_buf: [1024]u8 = undefined;
    var stdin_file = std.Io.File.stdin();
    var stdin_reader = stdin_file.reader(io, &stdin_buf);
    const stdin = &stdin_reader.interface;

    while (true) {
        const num1 = get_number_input(stdout, stdin, "First number: ") catch |err| {
            if (err == error.QuitRequested) break;
            if (err == error.EndOfStream) break;
            return err;
        };

        const num2 = get_number_input(stdout, stdin, "Second number: ") catch |err| {
            if (err == error.EndOfStream) break;
            return err;
        };

        const operator = get_operator_input(stdout, stdin) catch |err| {
            if (err == error.EndOfStream) break;
            return err;
        };

        const result = get_result(num1, num2, operator);
        try output_result(stdout, result);
    }
}

fn get_number_input(stdout: *std.Io.Writer, stdin: *std.Io.Reader, prompt: []const u8) !f64 {
    try stdout.writeAll(prompt);
    try stdout.flush();

    const line = stdin.takeDelimiterExclusive('\n') catch |err| {
        if (err == error.EndOfStream) return error.EndOfStream;
        return err;
    };

    stdin.toss(1);

    if (std.mem.eql(u8, line, "q")) {
        try stdout.writeAll("Goodbye!\n");
        try stdout.flush();
        return error.QuitRequested;
    }

    return parse_number(line) catch |err| {
        try stdout.print("Not a valid number! (Error: {})\n", .{err});
        try stdout.flush();
        return error.InvalidNumber;
    };
}

fn get_operator_input(stdout: *std.Io.Writer, stdin: *std.Io.Reader) !Operator {
    try stdout.writeAll("Add, Subtract, Multiply, Divide?: ");
    try stdout.flush();

    const operation = stdin.takeDelimiterExclusive('\n') catch |err| {
        if (err == error.EndOfStream) return error.EndOfStream;
        return err;
    };

    stdin.toss(1);

    return std.meta.stringToEnum(Operator, operation) orelse @panic("welp");
}

fn output_result(stdout: *std.Io.Writer, result: f64) !void {
    try stdout.print("Result: {d}\n", .{result});
    try stdout.flush();
}

pub fn get_result(num1: f64, num2: f64, operator: Operator) f64 {
    return switch (operator) {
        Operator.Add => add(num1, num2),
        Operator.Subtract => subtract(num1, num2),
        Operator.Multiply => multiply(num1, num2),
        Operator.Divide => divide(num1, num2),
    };
}

pub fn subtract(a: f64, b: f64) f64 {
    return a - b;
}

pub fn add(a: f64, b: f64) f64 {
    return a + b;
}

pub fn multiply(a: f64, b: f64) f64 {
    return a * b;
}

pub fn divide(a: f64, b: f64) f64 {
    return a / b;
}

pub fn parse_number(line: []const u8) !f64 {
    if (std.fmt.parseInt(i64, line, 10)) |int_val| {
        return @floatFromInt(int_val);
    } else |_| {
        return std.fmt.parseFloat(f64, line);
    }
}
