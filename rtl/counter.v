`default_nettype none

// 8-bit up-counter with synchronous reset, load and enable.
// Priority: rst > load > en.
module counter #(
    parameter WIDTH = 8
) (
    input  wire             clk,
    input  wire             rst,   // synchronous, active high
    input  wire             en,    // count up by 1 when high
    input  wire             load,  // load d when high
    input  wire [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q,
    output wire             wrap   // high when en is high and q is all ones
);

    always @(posedge clk) begin
        if (rst)       q <= {WIDTH{1'b0}};
        else if (load) q <= d;
        else if (en)   q <= q + 1'b1;
    end

    assign wrap = en & (&q);

endmodule

`default_nettype wire
