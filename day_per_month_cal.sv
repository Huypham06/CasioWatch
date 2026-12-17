module day_per_month_cal (
  input [3:0] month_i,
  input [6:0] low_part_of_year_number,
  input [6:0] high_part_of_year_number,
  output reg [4:0] day_max_o
);

  wire is_leap_year;
  assign is_leap_year = (low_part_of_year_number == 7'd0)
                        ? (high_part_of_year_number[1:0] == 2'b00)
                        : (low_part_of_year_number[1:0] == 2'b00);

  always @(*) begin
    case(month_i)
      4'd1: day_max_o = 5'd31;
      4'd2: day_max_o = is_leap_year ? 5'd29 : 5'd28;
      4'd3: day_max_o = 5'd31;
      4'd5: day_max_o = 5'd31;
      4'd7: day_max_o = 5'd31;
      4'd8: day_max_o = 5'd31;
      4'd10: day_max_o = 5'd31;
      4'd12: day_max_o = 5'd31;
      default: day_max_o = 5'd30;
    endcase
  end
      
endmodule
