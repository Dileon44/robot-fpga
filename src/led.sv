module Led #(
    parameter LED_CNT = 32'd50
) (
    input wire clk_i,
    output wire led_o
);

    reg [31:0] counter;
    reg led;

    initial begin
        counter = 32'b0;
        led     = 1'b0;
    end

    always @(posedge clk_i) begin
        counter <= counter + 1;
        if (counter == LED_CNT) begin
            led <= ~led;
            counter <= 32'b0;
        end
    end

    assign led_o = led;
endmodule