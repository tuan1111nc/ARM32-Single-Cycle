// Identical pin stimuli for mixed-language RTL and routed Verilog + SDF.
`timescale 1ns/1ps
module board_tb;
  reg clk100=0, btnc=1, btnu=0;
  reg [7:0] sw=0;
  wire [7:0] led;
  zed_top dut(.clk100(clk100),.btnc(btnc),.btnu(btnu),.sw(sw),.led(led));
  always #5 clk100=~clk100;
  task verify;
    input [7:0] select_sw,expected;
    begin
      sw=select_sw;
      #320; // eight CPU cycles; change switches away from synchronizer edge
      $display("CHECK t=%0t sw=%02h led=%02h expected=%02h",$time,sw,led,expected);
      if (led!==expected) begin $display("FAIL board_tb"); $finish; end
    end
  endtask
  initial begin
    #503; btnc=0;
    #3400;
    verify(8'h00,8'hA4);
    verify(8'h10,8'h4C);
    verify(8'h20,8'h60);
    verify(8'h43,8'h24);
    verify(8'h44,8'h04);
    verify(8'h47,8'h04);
    verify(8'h4A,8'hA4);
    verify(8'h4F,8'h68);
    verify(8'h60,8'h60);
    btnc=1;
    verify(8'hA0,8'h00);
    btnc=0;
    verify(8'hA0,8'h00);
    sw=0;
    #3600;
    verify(8'h00,8'hA4);
    $display("PASS board_tb");
  end
endmodule
