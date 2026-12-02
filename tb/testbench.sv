`timescale 1ns/1ps
module testbench;
  logic clk=0, reset=1;
  logic bit_in=0,half_valid=1,half_in=0; wire [1:0] encoded; wire decoded,valid,error;
  manchester_codec dut(.*);
  task tick;
    begin #2; clk=1; #2; clk=0; #2; end
  endtask
  initial begin
    $dumpfile("build/trace.vcd");
    $dumpvars(0,testbench);
    tick;
    reset=0;
    for(integer p=0;p<4;p++) begin
 half_in=(p>>1)&1; tick; half_in=p&1; tick;
 $display("ROW %02b %b %b %b",p[1:0],valid,error,decoded);
 if(valid!=(p==1 || p==2) || error!=(p==0 || p==3)) $fatal;
 if(valid && decoded!=p[1]) $fatal;
end
    for(integer frame=0;frame<256;frame++) begin
 for(integer j=7;j>=0;j--) begin
   bit_in=frame[j]; #1;
   if(encoded!=={bit_in,~bit_in}) $fatal(1,"Encoder mismatch");
   half_in=encoded[1]; tick; if(valid!==0 || error!==0) $fatal(1,"Early receiver response");
   half_in=encoded[0]; tick;
   if(valid!==1 || error!==0 || decoded!==bit_in) $fatal(1,"Frame mismatch");
 end
end
    $display("CHECK_OK");
    $finish;
  end
endmodule
