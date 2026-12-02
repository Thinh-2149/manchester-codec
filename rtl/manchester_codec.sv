module manchester_codec(
  input logic clk, reset, bit_in, half_valid, half_in,
  output logic [1:0] encoded, output logic decoded, valid, error
);
  assign encoded = {bit_in,~bit_in}; // 0 -> 01; 1 -> 10, left half first
  logic first_half, second;
  always_ff @(posedge clk) begin
    valid<=0; error<=0;
    if(reset) begin second<=0; decoded<=0; first_half<=0; end
    else if(half_valid) begin
      if(!second) first_half<=half_in;
      else if(first_half==half_in) error<=1;
      else begin decoded<=first_half; valid<=1; end
      second<=!second;
    end
  end
endmodule
