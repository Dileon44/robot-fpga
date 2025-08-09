`timescale 1ps/1ps

`include "lib/inc/_tb.vh"
`include "lib/inc/const.vh"
`include "lib/inc/spi.vh"
`include "lib/inc/signals.vh"
// `include "../inc/settings.vh"

`define TB_NAME           "led_tb"
`define FPGA_OSC_FREQ_MHZ 50

module Led_tb;
    wire test_clk_fpga;
    
    reg test_clk_fpga_en;
    reg test_nReset;
    reg test_enable;
    reg test_finish;

    initial begin
        $dumpfile(`DUMP_FILE_NAME);
        $dumpvars(
            1,
            Led_tb
        );
    end

    CLK_TB_Gen #(
        .CLK_FREQ  (`FPGA_OSC_FREQ_MHZ)
    ) clk_fpga_inst (
		 .clk_en_i (test_clk_fpga_en),
		 .clk_o    (test_clk_fpga)
	);

    Led Led_inst (
        .clk_i  (test_clk_fpga),
        .led_o  (led)
    );

    initial begin
        test_nReset       = 1'b1;
        test_enable       = 1'b1;
        test_finish       = 0;
        test_clk_fpga_en  = 1;
    end

    initial #0 begin: Main
        if (!test_finish) begin
            @(posedge test_finish);
        end

        $finish;
    end

    initial begin: TestBench
        #(20 * `TIME_ms);
        test_finish = 1;
    end
endmodule