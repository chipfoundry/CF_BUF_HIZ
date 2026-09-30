`timescale 1ns / 1ps

// Self-check for the ideal CF_BUF_HIZ behavioral core.
// Instantiates the customer wrap so the sim file list matches integration.

module tb_CF_BUF_HIZ;
    integer errors;

    reg vpwr;
    reg vgnd;
    reg lpwr;
    reg rail;
    reg rc;
    reg clk_chop;
    reg enable_hv;
    reg pd;
    reg disable_p;
    reg disable_n;
    reg bypass_p;
    reg bypass_n;
    reg vinp1;
    reg vinp2;
    reg [1:0] gain;

    wire out1;
    wire out2;
    wire vgnd1;
    wire vgnd_core;
    wire vpwr_core;
    wire vpwrb;
    wire vpwrb_clk;
    wire vpwr_acore;
    wire iref;
    wire iref_casc;
    wire vcm;

    CF_BUF_HIZ u_hiz (
        .out1(out1),
        .out2(out2),
        .lpwr(lpwr),
        .disable_p(disable_p),
        .disable_n(disable_n),
        .rail(rail),
        .rc(rc),
        .vgnd(vgnd),
        .vgnd1(vgnd1),
        .vgnd_core(vgnd_core),
        .vinp1(vinp1),
        .vinp2(vinp2),
        .vpwr(vpwr),
        .vpwr_core(vpwr_core),
        .vpwrb(vpwrb),
        .clk_chop(clk_chop),
        .gain(gain),
        .iref(iref),
        .iref_casc(iref_casc),
        .vpwrb_clk(vpwrb_clk),
        .enable_hv(enable_hv),
        .pd(pd),
        .bypass_p(bypass_p),
        .bypass_n(bypass_n),
        .vcm(vcm),
        .vpwr_acore(vpwr_acore)
    );

    task expect_bit;
        input got;
        input exp;
        input [8*48-1:0] tag;
        begin
            if (got !== exp) begin
                $display("FAIL %s got=%b exp=%b", tag, got, exp);
                errors = errors + 1;
            end else begin
                $display("PASS %s %b", tag, got);
            end
        end
    endtask

    initial begin
        errors = 0;
        vpwr = 1'b1;
        vgnd = 1'b0;
        lpwr = 1'b0;
        rail = 1'b0;
        rc = 1'b0;
        clk_chop = 1'b0;
        gain = 2'b00;
        vinp1 = 1'b1;
        vinp2 = 1'b0;
        enable_hv = 1'b1;
        pd = 1'b0;
        disable_p = 1'b0;
        disable_n = 1'b0;
        bypass_p = 1'b0;
        bypass_n = 1'b0;
        #1;
        expect_bit(out1, 1'b1, "out1 follows vinp1");
        expect_bit(out2, 1'b0, "out2 follows vinp2");

        pd = 1'b1;
        #1;
        expect_bit(out1, 1'bz, "out1 high-Z in power-down");
        expect_bit(out2, 1'bz, "out2 high-Z in power-down");

        pd = 1'b0;
        disable_p = 1'b1;
        #1;
        expect_bit(out1, 1'bz, "out1 high-Z when disable_p");
        expect_bit(out2, 1'b0, "out2 still follows vinp2");

        disable_p = 1'b0;
        disable_n = 1'b1;
        #1;
        expect_bit(out2, 1'bz, "out2 high-Z when disable_n");

        disable_n = 1'b0;
        enable_hv = 1'b0;
        #1;
        expect_bit(out1, 1'bz, "out1 high-Z without enable_hv");

        enable_hv = 1'b1;
        pd = 1'b1;
        bypass_p = 1'b1;
        bypass_n = 1'b1;
        vinp1 = 1'b0;
        vinp2 = 1'b1;
        #1;
        expect_bit(out1, 1'b0, "bypass_p passes vinp1");
        expect_bit(out2, 1'b1, "bypass_n passes vinp2");

        if (errors != 0) begin
            $display("FAILED %0d", errors);
            $fatal(1);
        end
        $display("ALL PASS");
        $finish;
    end
endmodule
