module controller (
  input clk,
  input rst_n,
  input set,
  input incr,
  input one_second_pulse_i,
  input half_second_pulse_i,
  input min_cnt_en_i,
  input hour_cnt_en_i,
  input day_cnt_en_i,
  input month_cnt_en_i,
  input low_part_year_cnt_en_i,
  input high_part_year_cnt_en_i,
  output sec_cnt_en_o,
  output min_cnt_en_o,
  output hour_cnt_en_o,
  output day_cnt_en_o,
  output month_cnt_en_o,
  output low_part_year_cnt_en_o,
  output high_part_year_cnt_en_o,
  output hour_or_month_display_o,
  output hex_01_display_en_o,
  output hex_23_display_en_o,
  output hex_45_display_en_o,
  output hex_67_display_en_o
);

  wire incr_en;
  assign incr_en = ~incr & half_second_pulse_i;
  reg [2:0] mode_cnt;
  reg blink_sig;
  always @(posedge clk, negedge rst_n) begin
    if(~rst_n)
      mode_cnt <= 3'd0;
    else if(one_second_pulse_i & ~set)
      mode_cnt <= mode_cnt + 3'd1;
  end
  
  always@(posedge clk or negedge rst_n) begin
    if(~rst_n)
      blink_sig <= 0;
    else if(half_second_pulse_i)
      blink_sig <= ~blink_sig;
  end
  
  assign sec_cnt_en_o            =  (mode_cnt == 3'd0) ? one_second_pulse_i : ((mode_cnt == 1) ? incr_en : 1'b0);
  assign min_cnt_en_o            =  (mode_cnt == 3'd0) ? min_cnt_en_i : ((mode_cnt == 2) ? incr_en : 1'b0);
  assign hour_cnt_en_o           =  (mode_cnt == 3'd0) ? hour_cnt_en_i : ((mode_cnt == 3) ? incr_en : 1'b0);
  assign day_cnt_en_o            =  (mode_cnt == 3'd0) ? day_cnt_en_i : ((mode_cnt == 4) ? incr_en : 1'b0);
  assign month_cnt_en_o          =  (mode_cnt == 3'd0) ? month_cnt_en_i : ((mode_cnt == 5) ? incr_en : 1'b0);
  assign low_part_year_cnt_en_o  =  (mode_cnt == 3'd0) ? low_part_year_cnt_en_i : ((mode_cnt == 6) ? incr_en : 1'b0);
  assign high_part_year_cnt_en_o =  (mode_cnt == 3'd0) ? high_part_year_cnt_en_i : ((mode_cnt == 7) ? incr_en : 1'b0);
  assign hour_or_month_display_o =  (mode_cnt == 3'd0) ? incr : ((mode_cnt < 4) ? 1'b1 : 1'b0);
  assign hex_01_display_en_o     =  (mode_cnt == 3'd0) ? ~incr : ((mode_cnt < 4) ? 1'b0 : ((mode_cnt == 3'd6) ? blink_sig : 1'b1));
  assign hex_23_display_en_o     = ((mode_cnt == 3'd1) | (mode_cnt == 3'd7)) ? blink_sig : 1'b1;
  assign hex_45_display_en_o     = ((mode_cnt == 3'd2) | (mode_cnt == 3'd5)) ? blink_sig : 1'b1;
  assign hex_67_display_en_o     = ((mode_cnt == 3'd3) | (mode_cnt == 3'd4)) ? blink_sig : 1'b1;

endmodule
