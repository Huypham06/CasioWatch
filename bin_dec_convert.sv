module bin_dec_convert (
  input  [6:0] bin0_i,
  input  [6:0] bin1_i,
  input  sel_i,
  output reg [3:0] dec_dozen_o,
  output reg [3:0] dec_unit_o
);
  //Add your code here
  wire [6:0] bin_sel;
  assign bin_sel = sel_i ? bin1_i : bin0_i;
  always @(*) begin
    if(bin_sel >= 7'd90)
      dec_dozen_o = 4'd9;
    else if(bin_sel >= 7'd80)
      dec_dozen_o = 4'd8;
    else if(bin_sel >= 7'd70)
      dec_dozen_o = 4'd7;
    else if(bin_sel >= 7'd60)
      dec_dozen_o = 4'd6;
    else if(bin_sel >= 7'd50)
      dec_dozen_o = 4'd5;
    else if(bin_sel >= 7'd40)
      dec_dozen_o = 4'd4;
    else if(bin_sel >= 7'd30)
      dec_dozen_o = 4'd3;
    else if(bin_sel >= 7'd20)
      dec_dozen_o = 4'd2;
    else if(bin_sel >= 7'd10)
      dec_dozen_o = 4'd1;
    else
      dec_dozen_o = 4'd0;
  end
  
  always @(*) begin
    if(bin_sel >= 7'd90)
      dec_unit_o = bin_sel - 7'd90;
    else if(bin_sel >= 7'd80)
      dec_unit_o = bin_sel -7'd80;
    else if(bin_sel >= 7'd70)
      dec_unit_o = bin_sel -7'd70;
    else if(bin_sel >= 7'd60)
      dec_unit_o = bin_sel -7'd60;
    else if(bin_sel >= 7'd50)
      dec_unit_o = bin_sel -7'd50;
    else if(bin_sel >= 7'd40)
      dec_unit_o = bin_sel -7'd40;
    else if(bin_sel >= 7'd30)
      dec_unit_o = bin_sel -7'd30;
    else if(bin_sel >= 7'd20)
      dec_unit_o = bin_sel -7'd20;
    else if(bin_sel >= 7'd10)
      dec_unit_o = bin_sel -7'd10;
    else
      dec_unit_o = bin_sel;
  end
endmodule
