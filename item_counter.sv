//item can be second, minute, hour, day, month, year
module item_counter (clk, rst_n, cnt_en_i, cnt_max_i, item_o, next_item_cnt_en_o);
  parameter P_ITEM_BITWIDTH = 6;
  parameter P_ITEM_MIN = 0;
  
  input clk;
  input rst_n;
  input cnt_en_i;
  input [P_ITEM_BITWIDTH-1:0] cnt_max_i;
  output reg [P_ITEM_BITWIDTH-1:0] item_o;
  output wire next_item_cnt_en_o;
  
  always @(posedge clk, negedge rst_n) begin
    if(~rst_n)
      item_o <= P_ITEM_MIN;
    else if(~cnt_en_i)
      item_o <= item_o;
    else if(item_o < cnt_max_i)
      item_o <= item_o + 1;
    else
      item_o <= P_ITEM_MIN;
  end
  
  assign next_item_cnt_en_o = (item_o >= cnt_max_i) & cnt_en_i;

endmodule
