module casio_watch_top (
  input clk,   //CLOCK_50
  input rst_n, //KEY[0]
  input set,   //KEY[1]
  input incr,  //KEY[2]
  output [6:0] HEX0,
  output [6:0] HEX1,
  output [6:0] HEX2,
  output [6:0] HEX3,
  output [6:0] HEX4,
  output [6:0] HEX5,
  output [6:0] HEX6,
  output [6:0] HEX7
);
  parameter P_CLK_FREQ_SOURCE = 50000000;
  wire one_second_pulse, half_second_pulse;
  wire sec_cnt_en, min_cnt_en, hour_cnt_en, day_cnt_en, month_cnt_en, low_part_year_cnt_en, high_part_year_cnt_en;
  wire min_cnt_en_pre, hour_cnt_en_pre, day_cnt_en_pre, month_cnt_en_pre, low_part_year_cnt_en_pre, high_part_year_cnt_en_pre;
  wire hour_or_month_display;
  wire hex_01_display_en;
  wire hex_23_display_en;
  wire hex_45_display_en;
  wire hex_67_display_en;
  wire [5:0] sec;
  wire [5:0] min;
  wire [4:0] hour;
  wire [4:0] day;
  wire [3:0] month;
  wire [6:0] low_part_year;
  wire [6:0] high_part_year;
  wire [4:0] day_max;
  wire [3:0] HEX0_in;
  wire [3:0] HEX1_in;
  wire [3:0] HEX2_in;
  wire [3:0] HEX3_in;
  wire [3:0] HEX4_in;
  wire [3:0] HEX5_in;
  wire [3:0] HEX6_in;
  wire [3:0] HEX7_in;
  
  frequency_divider #(.P_CLK_FREQ_SOURCE(P_CLK_FREQ_SOURCE), .P_CLK_FREQ_DESTINATION(1)) one_second_pulse_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .clk_en_o(one_second_pulse)
  );
  
  frequency_divider #(.P_CLK_FREQ_SOURCE(P_CLK_FREQ_SOURCE), .P_CLK_FREQ_DESTINATION(2)) half_second_pulse_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .clk_en_o(half_second_pulse)
  );
  
  day_per_month_cal day_per_month_cal_inst (
    .month_i(month),
    .low_part_of_year_number(low_part_year),
    .high_part_of_year_number(high_part_year),
    .day_max_o(day_max)
  );
  
  item_counter #(.P_ITEM_BITWIDTH(6), .P_ITEM_MIN(0)) second_counter_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .cnt_en_i(sec_cnt_en),
    .cnt_max_i(6'd59),
    .item_o(sec),
    .next_item_cnt_en_o(min_cnt_en_pre)
  );
  
  item_counter #(.P_ITEM_BITWIDTH(6), .P_ITEM_MIN(0)) minute_counter_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .cnt_en_i(min_cnt_en),
    .cnt_max_i(6'd59),
    .item_o(min),
    .next_item_cnt_en_o(hour_cnt_en_pre)
  );
  
  item_counter #(.P_ITEM_BITWIDTH(5), .P_ITEM_MIN(0)) hour_counter_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .cnt_en_i(hour_cnt_en),
    .cnt_max_i(5'd23),
    .item_o(hour),
    .next_item_cnt_en_o(day_cnt_en_pre)
  );
  
  item_counter #(.P_ITEM_BITWIDTH(5), .P_ITEM_MIN(1)) day_counter_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .cnt_en_i(day_cnt_en),
    .cnt_max_i(day_max),
    .item_o(day),
    .next_item_cnt_en_o(month_cnt_en_pre)
  );
  
  item_counter #(.P_ITEM_BITWIDTH(4), .P_ITEM_MIN(1)) month_counter_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .cnt_en_i(month_cnt_en),
    .cnt_max_i(4'd12),
    .item_o(month),
    .next_item_cnt_en_o(low_part_year_cnt_en_pre)
  );
  
  item_counter #(.P_ITEM_BITWIDTH(7), .P_ITEM_MIN(0)) low_part_year_counter_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .cnt_en_i(low_part_year_cnt_en),
    .cnt_max_i(7'd99),
    .item_o(low_part_year),
    .next_item_cnt_en_o(high_part_year_cnt_en_pre)
  );
  
  item_counter #(.P_ITEM_BITWIDTH(7), .P_ITEM_MIN(0)) high_part_year_counter_inst (
    .clk(clk), 
    .rst_n(rst_n), 
    .cnt_en_i(high_part_year_cnt_en),
    .cnt_max_i(7'd99),
    .item_o(high_part_year),
    .next_item_cnt_en_o()
  );
  controller controller_inst (
    .clk(clk),
    .rst_n(rst_n),
    .set(set),
    .incr(incr),
    .one_second_pulse_i(one_second_pulse),
    .half_second_pulse_i(half_second_pulse),
    .min_cnt_en_i(min_cnt_en_pre),
    .hour_cnt_en_i(hour_cnt_en_pre),
    .day_cnt_en_i(day_cnt_en_pre),
    .month_cnt_en_i(month_cnt_en_pre),
    .low_part_year_cnt_en_i(low_part_year_cnt_en_pre),
    .high_part_year_cnt_en_i(high_part_year_cnt_en_pre),
    .sec_cnt_en_o(sec_cnt_en),
    .min_cnt_en_o(min_cnt_en),
    .hour_cnt_en_o(hour_cnt_en),
    .day_cnt_en_o(day_cnt_en),
    .month_cnt_en_o(month_cnt_en),
    .low_part_year_cnt_en_o(low_part_year_cnt_en),
    .high_part_year_cnt_en_o(high_part_year_cnt_en),
    .hour_or_month_display_o(hour_or_month_display),
    .hex_01_display_en_o(hex_01_display_en),
    .hex_23_display_en_o(hex_23_display_en),
    .hex_45_display_en_o(hex_45_display_en),
    .hex_67_display_en_o(hex_67_display_en)
  );
  
  bin_dec_convert bin_dec_convert_inst0(
    .bin0_i(low_part_year),
    .bin1_i(7'd0),
    .sel_i(hour_or_month_display),
    .dec_dozen_o(HEX1_in),
    .dec_unit_o(HEX0_in)
  );
  
  bin_dec_convert bin_dec_convert_inst1(
    .bin0_i(high_part_year),
    .bin1_i({1'b0, sec}),
    .sel_i(hour_or_month_display),
    .dec_dozen_o(HEX3_in),
    .dec_unit_o(HEX2_in)
  );
  
  bin_dec_convert bin_dec_convert_inst2(
    .bin0_i({3'd0,month}),
    .bin1_i({1'b0,min}),
    .sel_i(hour_or_month_display),
    .dec_dozen_o(HEX5_in),
    .dec_unit_o(HEX4_in)
  );
  
  bin_dec_convert bin_dec_convert_inst3(
    .bin0_i({2'd0,day}),
    .bin1_i({2'd0,hour}),
    .sel_i(hour_or_month_display),
    .dec_dozen_o(HEX7_in),
    .dec_unit_o(HEX6_in)
  );
  
  display_7_seg display_7_seg_HEX0 (
    .in(HEX0_in),
    .en(hex_01_display_en),
    .out(HEX0)
  );
  
  display_7_seg display_7_seg_HEX1 (
    .in(HEX1_in),
    .en(hex_01_display_en),
    .out(HEX1)
  );
  
  display_7_seg display_7_seg_HEX2 (
    .in(HEX2_in),
    .en(hex_23_display_en),
    .out(HEX2)
  );
  
  display_7_seg display_7_seg_HEX3 (
    .in(HEX3_in),
    .en(hex_23_display_en),
    .out(HEX3)
  );
  
  display_7_seg display_7_seg_HEX4 (
    .in(HEX4_in),
    .en(hex_45_display_en),
    .out(HEX4)
  );
  
  display_7_seg display_7_seg_HEX5 (
    .in(HEX5_in),
    .en(hex_45_display_en),
    .out(HEX5)
  );
  
  display_7_seg display_7_seg_HEX6 (
    .in(HEX6_in),
    .en(hex_67_display_en),
    .out(HEX6)
  );
  
  display_7_seg display_7_seg_HEX7 (
    .in(HEX7_in),
    .en(hex_67_display_en),
    .out(HEX7)
  );
    
endmodule
