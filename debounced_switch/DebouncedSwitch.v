module DebouncedSwitch (
  input wire CLK,
  input wire SW,
  output wire d_SW
);

    parameter c_DEBOUNCE_TIME = 250000; // 250000 cycles = 10ms at 25 MHz

    reg r_SW1 = 1'b0;
    reg [17:0] r_count = 18'b0;
    always @(posedge CLK)
    begin
        // r_SW is the filtered switch state
        // if the noisy swith and filtered switch are different, increment the counter
        if (SW !== r_SW1 && r_count < c_DEBOUNCE_TIME) r_count <= r_count + 1;
        else if (r_count == c_DEBOUNCE_TIME)
        begin
            r_count <= 0;
            r_SW1 <= SW;
        end
        else r_count <= 0;
    end

    assign d_SW = r_SW1;

endmodule