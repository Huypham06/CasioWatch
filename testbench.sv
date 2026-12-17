`include "design_paramters.sv"

`timescale 1ns/1ps
module CASIO_WATCH_TB;
  // Inputs
  reg clk, rst_n;
  reg set, incr;
  wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;

  integer err_cnt;

  casio_watch_top #(.P_CLK_FREQ_SOURCE(`SYS_CLK_FREQ)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .set(set),
    .incr(incr),
    .HEX0(HEX0),
    .HEX1(HEX1),
    .HEX2(HEX2),
    .HEX3(HEX3),
    .HEX4(HEX4),
    .HEX5(HEX5),
    .HEX6(HEX6),
    .HEX7(HEX7)
  );

  initial begin
    clk = 1'b1;
  end

  always begin
    #5 clk = ~clk;
  end

  // Helper: advance mode_cnt by `n` steps (mode 0..7 wraps mod 8)
  task automatic advance_mode(input integer n);
    begin
      set = 1'b0;
      repeat (`SYS_CLK_FREQ * n) @(negedge clk);
      set = 1'b1;
    end
  endtask

  // Helper: increment currently selected field by `n` steps
  task automatic increment_field(input integer n);
    begin
      if (n > 0) begin
        incr = 1'b0;
        repeat ((`SYS_CLK_FREQ / 2) * n) @(negedge clk);
        incr = 1'b1;
      end
    end
  endtask

  // Helper: run normal clock mode for `secs` seconds
  task automatic run_seconds(input integer secs);
    begin
      repeat (`SYS_CLK_FREQ * secs) @(negedge clk);
    end
  endtask

  // Helper: set target time/date right after reset (00:00:00 01/01/0000).
  // Note: holding set=0 for 1s in mode 0 ticks `sec` from 0 -> 1 as mode transitions 0 -> 1.
  task automatic set_time_date_from_reset(
    input integer target_hour,
    input integer target_min,
    input integer target_sec,
    input integer target_day,
    input integer target_month,
    input integer target_y_high,
    input integer target_y_low
  );
    integer d_sec;
    begin
      d_sec = (target_sec >= 1) ? (target_sec - 1) : 59;
      advance_mode(1); increment_field(d_sec);          // mode 1: sec (already 1 after 0->1)
      advance_mode(1); increment_field(target_min);     // mode 2: min
      advance_mode(1); increment_field(target_hour);    // mode 3: hour
      advance_mode(1); increment_field(target_day - 1); // mode 4: day (starts at 1)
      advance_mode(1); increment_field(target_month - 1); // mode 5: month (starts at 1)
      advance_mode(1); increment_field(target_y_low);   // mode 6: low_part_year
      advance_mode(1); increment_field(target_y_high);  // mode 7: high_part_year
      advance_mode(1);                                  // back to mode 0
    end
  endtask

  task automatic check_state(
    input string label,
    input integer exp_hour,
    input integer exp_min,
    input integer exp_sec,
    input integer exp_day,
    input integer exp_month,
    input integer exp_y_high,
    input integer exp_y_low
  );
    begin
      if (dut.hour !== exp_hour || dut.min !== exp_min || dut.sec !== exp_sec ||
          dut.day !== exp_day || dut.month !== exp_month ||
          dut.high_part_year !== exp_y_high || dut.low_part_year !== exp_y_low) begin
        $display("[FAIL] %s: got %02d:%02d:%02d %02d/%02d/%02d%02d, expected %02d:%02d:%02d %02d/%02d/%02d%02d",
          label,
          dut.hour, dut.min, dut.sec, dut.day, dut.month, dut.high_part_year, dut.low_part_year,
          exp_hour, exp_min, exp_sec, exp_day, exp_month, exp_y_high, exp_y_low);
        err_cnt = err_cnt + 1;
      end else begin
        $display("[PASS] %s: %02d:%02d:%02d %02d/%02d/%02d%02d",
          label,
          dut.hour, dut.min, dut.sec, dut.day, dut.month, dut.high_part_year, dut.low_part_year);
      end
    end
  endtask

  task automatic do_reset();
    begin
      @(negedge clk);
      set   = 1'b1;
      incr  = 1'b1;
      rst_n = 1'b0;
      repeat (2) @(negedge clk);
      rst_n = 1'b1;
    end
  endtask

  initial begin
    err_cnt = 0;
    set = 1'b1;
    incr = 1'b1;
    rst_n = 1'b1;

    // 1. Reset check
    do_reset();
    check_state("After reset", 0, 0, 0, 1, 1, 0, 0);

    // 2. Clock mode: run 10 minutes
    run_seconds(60 * 10);
    check_state("After 10 min", 0, 10, 0, 1, 1, 0, 0);

    // 3. Adjust minute (+45 -> 55), return to clock mode, run 15 minutes (-> 01:10:01)
    //    (1 second ticks while holding set=0 in mode 0 before entering mode 1)
    advance_mode(2);
    increment_field(45);
    advance_mode(6);
    run_seconds(60 * 15);
    check_state("After +45 min adjust & 15 min run", 1, 10, 1, 1, 1, 0, 0);

    // 4. Display day/month/year mode (incr = 0 in mode 0)
    incr = 1'b0;
    run_seconds(3);
    if (HEX0 === 7'b1111111 || HEX1 === 7'b1111111) begin
      $display("[FAIL] Date display mode: HEX0/HEX1 should be enabled");
      err_cnt = err_cnt + 1;
    end else begin
      $display("[PASS] Date display mode active (HEX7..0=%b_%b_%b_%b_%b_%b_%b_%b)",
        HEX7, HEX6, HEX5, HEX4, HEX3, HEX2, HEX1, HEX0);
    end
    incr = 1'b1;

    // 5. Leap year test: 28/02/2024 23:59:58 -> 29/02/2024 00:00:00 -> 01/03/2024 00:00:00
    do_reset();
    set_time_date_from_reset(23, 59, 58, 28, 2, 20, 24);
    check_state("Set 28/02/2024 23:59:58", 23, 59, 58, 28, 2, 20, 24);
    run_seconds(2);
    check_state("Leap year Feb 28 -> Feb 29", 0, 0, 0, 29, 2, 20, 24);
    run_seconds(86400);
    check_state("Leap year Feb 29 -> Mar 01", 0, 0, 0, 1, 3, 20, 24);

    // 6. Century non-leap year test: 28/02/2100 23:59:58 -> 01/03/2100 00:00:00
    do_reset();
    set_time_date_from_reset(23, 59, 58, 28, 2, 21, 0);
    check_state("Set 28/02/2100 23:59:58", 23, 59, 58, 28, 2, 21, 0);
    run_seconds(2);
    check_state("Non-leap century 2100 Feb 28 -> Mar 01", 0, 0, 0, 1, 3, 21, 0);

    // 7. Century rollover test: 31/12/2099 23:59:58 -> 01/01/2100 00:00:00
    do_reset();
    set_time_date_from_reset(23, 59, 58, 31, 12, 20, 99);
    check_state("Set 31/12/2099 23:59:58", 23, 59, 58, 31, 12, 20, 99);
    run_seconds(2);
    check_state("Year rollover 2099 -> 2100", 0, 0, 0, 1, 1, 21, 0);

    if (err_cnt == 0)
      $display("===== ALL TESTS PASSED =====");
    else
      $display("===== TESTS FAILED: %0d error(s) =====", err_cnt);

    #15;
    $stop;
  end

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end

endmodule
