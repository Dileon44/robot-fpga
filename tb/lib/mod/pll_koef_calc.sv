    reg [`CLK_FBDSEL_MSB:0]    clocking_fbdsel;
    reg [`CLK_IDSEL_MSB:0]     clocking_idsel;
    reg [`CLK_ODSEL_MSB:0]     clocking_odsel;
    reg [17:0]                 koefs = 0;

    initial begin
        // #(1 * `TIME_mus);
        koefs = CalculateSelKoef1(27, 24);
        clocking_fbdsel <= koefs[5:0];
        clocking_idsel  <= koefs[11:6];
        clocking_odsel  <= koefs[17:12];
        // #(1 * `TIME_mus);
    end

    function reg [17:0] CalculateSelKoef1(real fin, real fout_desired);
        reg [6:0] fb_sel;
        reg [6:0] i_sel;

        reg [5:0] fb_sel_total;
        reg [5:0] i_sel_total;
        reg [5:0] o_sel_total;
        reg [17:0] result;
        real fout_cur;
        real er_cur;
        real er_prev;
        
        begin
            er_prev = 100.0;

            for (fb_sel = 1; fb_sel <= 10; fb_sel++) begin
                for (i_sel = 1; i_sel <= 10; i_sel++) begin
                    fout_cur = fin * fb_sel / i_sel;
                    // $display("fout_cur = %3.1f, fb_sel = %2d, i_sel = %2d", fout_cur, fb_sel, i_sel);
                    if (fout_cur >= fout_desired) begin
                        er_cur = fout_cur - fout_desired;
                        // $display("fout_cur >= fout_desired");
                    end else begin
                        er_cur = fout_desired - fout_cur;
                        // $display("fout_cur < fout_desired");
                    end
                    // $display("er_cur = %3.1f", er_cur);

                    if (er_cur < er_prev) begin
                        // $display("~fb = %6b, (fb = %6b), ~i = %6b (i = %6b)", ~(fb_sel[5:0] - 6'h01), fb_sel[5:0], ~(i_sel[5:0] - 6'h01), i_sel[5:0]);
                        // $display("OVC = %6b\n", CalcOvcSel1(fout_cur));
                        
                        er_prev = er_cur;
                        fb_sel_total = {~(fb_sel[5:0] - 6'h01)};
                        i_sel_total  = {~(i_sel[5:0] - 6'h01)};
                        o_sel_total = CalcOvcSel1(fout_cur);
                        result = { o_sel_total, i_sel_total, fb_sel_total };
                    end else begin
                        // $display("er_cur >= er_prev\n");
                    end
                end
            end

            $display("\n============= PLL koefficients ==============");
            $display("fout_desired = %3.3f", fout_desired);
            $display("fb_sel       = %6b\ni_sel        = %6b\no_sel        = %6b", fb_sel_total, i_sel_total, o_sel_total);
            $display("=============================================\n");
            CalculateSelKoef1 = result;
        end
    endfunction

    function reg [5:0] CalcOvcSel1(real fout_cur);
        real odiv_real;

        begin
            odiv_real = 400.0 / fout_cur;

            if (odiv_real < 2.0) begin
                CalcOvcSel1 = 6'b111111;
            end else if (odiv_real < 4.0) begin
                CalcOvcSel1 = 6'b111110;
            end else if (odiv_real < 8.0) begin
                CalcOvcSel1 = 6'b111100;
            end else if (odiv_real < 16.0) begin
                CalcOvcSel1 = 6'b111000;
            end else if (odiv_real < 32.0) begin
                CalcOvcSel1 = 6'b110000;
            end else if (odiv_real < 48.0) begin
                CalcOvcSel1 = 6'b101000;
            end else if (odiv_real < 64.0) begin
                CalcOvcSel1 = 6'b100000;
            end else if (odiv_real < 80.0) begin
                CalcOvcSel1 = 6'b011000;
            end else if (odiv_real < 96.0) begin
                CalcOvcSel1 = 6'b010000;
            end else if (odiv_real < 112.0) begin
                CalcOvcSel1 = 6'b001000;
            end else if (odiv_real < 128.0) begin
                CalcOvcSel1 = 6'b000000;
            end else begin
                CalcOvcSel1 = 6'b010101; // error
            end
        end
    endfunction