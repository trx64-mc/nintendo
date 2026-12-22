// A second cartridge after the first on one bitstream (board report 2026-12-22, issue 428): the application's start of a cartridge - hold, the boot ROM,
// the mapper byte and masks, the image into the DDR2 model, the work RAM filled with 0, the battery RAM with $FF, the region, release - done once for program 1
// (+ROM1, 1 MiB LoROM, +PAL1, no battery RAM) and then again for program 2 (+ROM2, 512 KiB, battery RAM, NTSC), or for program 2 alone (no +ROM1). The machine is
// never reconfigured in between, as with the board's "Restart core". Program 2 (prog/swap2.s) leaves its findings at $7E0300 .. $7E03FF; they are printed as
// "SNES r <hex>" lines for sim/run.sh's mode swap to compare. +SNAP=<file>: a VCD of every signal of the machine at the clock its reset ends.
//   plusargs: +ROM1= +ROM2= +IPL= +PAL1 +PAL2 +MASK1=<hex> +MASK2=<hex> +RAM2=<hex> +MS=<machine milliseconds for each program> +SNAP=<file>
`timescale 1ns / 1ps
module tb_swap;
    reg cpu_clk = 0, ui_clk = 0, sys_clk = 0, mclk = 0;
    always #5 cpu_clk = ~cpu_clk;
    always #6.6667 ui_clk = ~ui_clk;
    always #15.86 sys_clk = ~sys_clk;
    always #40.69 mclk = ~mclk;
    reg sys_rst = 1, ui_rst = 1;
    reg         cw_we = 0, cw_re = 0;
    reg  [16:0] cw_addr = 0;
    reg  [7:0]  cw_wdata = 0;
    wire [7:0]  cw_rdata;
    wire        cw_ack, cw_irq, halted, running;
    wire [26:0] c_addr, e_addr;
    wire [2:0]  c_cmd, e_cmd;
    wire        c_en, e_en, c_rdy, e_rdy, c_wdf_wren, e_wdf_wren, c_rd_valid;
    wire [127:0] c_wdf_data, e_wdf_data, c_rd_data;
    wire [15:0] c_wdf_mask, e_wdf_mask;
    wire signed [23:0] audio_l, audio_r;
    reg [7:0] ac = 8'd0; reg asen = 1'b0;
    always @(posedge mclk) begin ac <= ac + 8'd1; asen <= (ac == 8'd127); end
    wire [3:0]  pix_color;
    wire [9:0]  pix_x;
    wire [8:0]  pix_y;
    snes_core #(.ID_TRX2(0)) dut (
        .sys_clk(sys_clk), .sys_rst(sys_rst), .cpu_clk(cpu_clk), .mclk(mclk), .ui_clk(ui_clk), .ui_rst(ui_rst),
        .reset_req(1'b0), .halt_req(1'b0), .halted(halted), .running(running),
        .c64_joy1(5'd0), .c64_joy2(5'd0), .c64_keys(64'd0),
        .pix_color(pix_color), .pix_x(pix_x), .pix_y(pix_y), .audio_l(audio_l), .audio_r(audio_r), .audio_sample_en(asen),
        .cw_we(cw_we), .cw_re(cw_re), .cw_addr(cw_addr), .cw_wdata(cw_wdata), .cw_rdata(cw_rdata), .cw_ack(cw_ack), .cw_irq(cw_irq),
        .px_we(), .px_re(), .px_rdata(8'd0), .px_ev_vsync(1'b0), .px_ev_flip(1'b0), .build(32'h12345678), .ddr_cal(64'd0),
        .dbg_re(1'b0), .dbg_addr(12'd0), .j_rdata(), .j_rvalid(),
        .e_addr(e_addr), .e_cmd(e_cmd), .e_en(e_en), .e_rdy(e_rdy), .e_wdf_data(e_wdf_data), .e_wdf_mask(e_wdf_mask), .e_wdf_wren(e_wdf_wren),
        .c_addr(c_addr), .c_cmd(c_cmd), .c_en(c_en), .c_rdy(c_rdy), .c_wdf_data(c_wdf_data), .c_wdf_mask(c_wdf_mask), .c_wdf_wren(c_wdf_wren),
        .c_rd_data(c_rd_data), .c_rd_valid(c_rd_valid)
    );
    snes_ddr2c cm (.ui_clk(ui_clk), .c_addr(c_addr), .c_cmd(c_cmd), .c_en(c_en), .c_rdy(c_rdy), .c_wdf_data(c_wdf_data), .c_wdf_mask(c_wdf_mask),
                   .c_wdf_wren(c_wdf_wren), .c_rd_data(c_rd_data), .c_rd_valid(c_rd_valid));
    snes_ddr2e em (.ui_clk(ui_clk), .e_addr(e_addr), .e_cmd(e_cmd), .e_en(e_en), .e_rdy(e_rdy), .e_wdf_data(e_wdf_data), .e_wdf_wren(e_wdf_wren));

    task cw_wr(input [16:0] a, input [7:0] d);
        begin
            @(posedge cpu_clk); cw_addr <= a; cw_wdata <= d; cw_we <= 1'b1;
            @(posedge cpu_clk); cw_we <= 1'b0;
        end
    endtask
    function [7:0] ddr_byte(input [31:0] off);
        ddr_byte = cm.mem[off >> 4][8 * off[3:0] +: 8];
    endfunction
    task put_byte(input [31:0] off, input [7:0] b);
        cm.mem[off >> 4][8 * off[3:0] +: 8] = b;
    endtask

    reg [7:0] img [0:8388607];
    reg [7:0] ipl [0:63];
    integer fd, n, i, k, imgn;
    reg [1023:0] fname;
    integer max_ms, clocks = 0;
    reg [23:0] mask1, mask2, ram2;
    reg [7:0] t8;
    reg [23:0] lo, hi;
    reg [63:0] vh;
    always @(posedge cpu_clk) clocks <= clocks + 1;

    integer loads = 0, snap_at = 0;
    function integer rams_used(input integer dummy);
        integer q;
        begin
            rams_used = 0;
            for (q = 0; q < 32768; q = q + 1) rams_used = rams_used + (dut.vram1[q] != 8'h00) + (dut.vram2[q] != 8'h00);
            for (q = 0; q < 65536; q = q + 1) rams_used = rams_used + (dut.aram[q] != 8'h00);
        end
    endfunction
    reg snap_done = 1'b0;
    reg armed = 1'b0;
    // the application's start of a cartridge (cores/snes/app/lib/snes.cc snes_run, snes_init, boot_finish)
    task app_load(input [1023:0] file, input pal, input [23:0] rmask, input [23:0] bmask, input [7:0] bsfill);
        begin
            for (i = 0; i < 8388608; i = i + 1) img[i] = 8'h00;
            fd = $fopen(file, "rb");
            if (fd == 0) begin $display("SNES FAIL cannot open the image"); $finish; end
            imgn = $fread(img, fd);
            $fclose(fd);
            if (loads == 1) $display("SNES rams of the first program: %0d bytes not zero", rams_used(0));
            cw_wr(17'h0A0, 8'h01);                                    // hold
            for (i = 0; i < 64; i = i + 1) begin cw_wr(17'h100 + i, ipl[i]); repeat (200) @(posedge cpu_clk); end   // 2 us a byte
            cw_wr(17'h0D0, 8'h00); cw_wr(17'h0D1, 8'h00); cw_wr(17'h0D2, 8'h00); cw_wr(17'h0D3, 8'h01);   // CART_BASE 0x01000000
            repeat (200000) @(posedge cpu_clk);                       // delay_ms(2)
            cw_wr(17'h0A2, 8'h00);                                    // LoROM
            cw_wr(17'h0D8, rmask[7:0]); cw_wr(17'h0D9, rmask[15:8]); cw_wr(17'h0DA, rmask[23:16]);
            cw_wr(17'h0DC, bmask[7:0]); cw_wr(17'h0DD, bmask[15:8]); cw_wr(17'h0DE, bmask[23:16]);
            for (i = 0; i < imgn; i = i + 1) put_byte(i, img[i]);       // the image; what the previous one left beyond it stays, as in the DDR2
            for (i = 0; i < 131072; i = i + 1) put_byte(32'h800000 + i, 8'h00);   // fill_ddr WRAM 0
            if (bmask != 0) for (i = 0; i <= bmask; i = i + 1) put_byte(32'h820000 + i, bsfill);
            cw_wr(17'h0A1, pal ? 8'h01 : 8'h00);                      // SYSTEM
            armed = (loads == snap_at);
            n = rams_used(0);                                         // issue 428: the video RAM and the audio RAM are clear, as after the power-up
            $display("SNES %s clear: %0d bytes of the video and audio RAM are not zero at the release", n == 0 ? "PASS" : "FAIL", n);
            cw_wr(17'h0A0, 8'h00);                                    // release
        end
    endtask
    task wait_done(input integer ms);
        begin
            t8 = 8'h00;
            k = clocks;
            while (t8 != 8'hD0 && clocks < k + ms * 100000) begin
                repeat (20000) @(posedge cpu_clk);
                t8 = ddr_byte(32'h800000 + 32'hFFFF);
            end
        end
    endtask

    // a snapshot of every signal of the machine at the clock its reset ends (the first load's is not taken: +SNAP names the file of the load that is compared)
    always @(negedge dut.mrst_q) if ($test$plusargs("SNAP") && !snap_done && armed) begin
        snap_done = 1'b1;
        $value$plusargs("SNAP=%s", fname);
        $dumpfile(fname);
        $dumpvars(0, dut);
        #1 $dumpflush; $finish;
    end

    // the audio RAM writes of the machine after the last release, by region: the echo buffer of the first program is at $1000..$2FFF (prog/swap1.s)
    integer gap;
    reg cnt_on = 1'b0;
    integer aw_echo = 0, aw_other = 0, aw_first = -1;
    always @(posedge cpu_clk) if (dut.ce && !dut.aram_ce_n && !dut.aram_we_n && cnt_on && dut.running_i) begin
        if (dut.aram_addr >= 16'h1000 && dut.aram_addr < 16'h3000) aw_echo <= aw_echo + 1; else aw_other <= aw_other + 1;
    end
    initial begin
        if (!$value$plusargs("MS=%d", max_ms)) max_ms = 100;
        if (!$value$plusargs("MASK1=%h", mask1)) mask1 = 24'h0FFFFF;
        if (!$value$plusargs("MASK2=%h", mask2)) mask2 = 24'h07FFFF;
        if (!$value$plusargs("RAM2=%h", ram2)) ram2 = 24'h0007FF;
        if (!$value$plusargs("IPL=%s", fname)) begin $display("SNES FAIL no +IPL"); $finish; end
        fd = $fopen(fname, "rb");
        n = $fread(ipl, fd);
        $fclose(fd);
        repeat (50) @(posedge cpu_clk);
        sys_rst = 0; ui_rst = 0;
        repeat (20) @(posedge cpu_clk);
        if ($value$plusargs("ROM1=%s", fname)) begin
            snap_at = 1;
            app_load(fname, $test$plusargs("PAL1"), mask1, 24'd0, 8'hFF);
            loads = 1;
            wait_done(max_ms);
            $display("SNES p1 done=%0d frames-ish clocks=%0d", t8 == 8'hD0, clocks);
            if (!$value$plusargs("GAP=%d", gap)) gap = 3000000;
            repeat (gap) @(posedge cpu_clk);                          // it runs on (default 30 ms: the sound program, the IRQs, the HDMA)
        end
        $value$plusargs("ROM2=%s", fname);
        cnt_on = 1'b1;
        app_load(fname, $test$plusargs("PAL2"), mask2, ram2, 8'hFF);
        wait_done(max_ms);
        if (t8 != 8'hD0) begin
            $display("SNES FAIL timeout: program 2 did not finish, stage %02h", ddr_byte(32'h800310));
            lo = 24'hFFFFFF; hi = 24'h000000;
            for (i = 0; i < 100000; i = i + 1) begin @(posedge cpu_clk); if (dut.rom_addr < lo) lo = dut.rom_addr; if (dut.rom_addr > hi) hi = dut.rom_addr; end
            $display("SNES aram400 %02h %02h %02h %02h %02h %02h", dut.aram[16'h400], dut.aram[16'h401], dut.aram[16'h402], dut.aram[16'h403], dut.aram[16'h404], dut.aram[16'h405]);
            $display("SNES pc range %06h .. %06h  dp %02h %02h %02h %02h %02h %02h", lo, hi, ddr_byte(32'h800000), ddr_byte(32'h800001), ddr_byte(32'h800002), ddr_byte(32'h800003), ddr_byte(32'h800004), ddr_byte(32'h800005));
        end
        repeat (200000) @(posedge cpu_clk);
        $write("SNES r");
        for (i = 0; i < 128; i = i + 1) $write(" %02h", ddr_byte(32'h800300 + i));
        $write("\n");
        $write("SNES dma");
        for (i = 0; i < 24; i = i + 1) $write(" %02h", ddr_byte(32'h800340 + i));
        $write("\n");
        $display("SNES stage %02h region %02h aa %02h bb %02h cc %02h 5a %02h vmax %02h%02h sram0 %02h sum %02h b5 %02h dmasum %02h vram %02h%02h cg %02h%02h oam %02h%02h mul %02h nmis %02h",
                 ddr_byte(32'h800310), ddr_byte(32'h800300), ddr_byte(32'h800303), ddr_byte(32'h800304), ddr_byte(32'h800305), ddr_byte(32'h800306), ddr_byte(32'h800308), ddr_byte(32'h800307),
                 ddr_byte(32'h800309), ddr_byte(32'h80030A), ddr_byte(32'h80030B), ddr_byte(32'h80030C), ddr_byte(32'h80030F), ddr_byte(32'h800311), ddr_byte(32'h800314), ddr_byte(32'h800315),
                 ddr_byte(32'h800316), ddr_byte(32'h800317), ddr_byte(32'h800318), ddr_byte(32'h800319));
        $display("SNES aram1400 %02h %02h %02h %02h %02h  aram0400 %02h %02h %02h %02h %02h  dspflg=%02h", dut.aram[16'h1400], dut.aram[16'h1401], dut.aram[16'h1402], dut.aram[16'h1403], dut.aram[16'h1404], dut.aram[16'h400], dut.aram[16'h401], dut.aram[16'h402], dut.aram[16'h403], dut.aram[16'h404], dut.m.snes_i.dsp.regram.ram[7'h6C]);
        n = 0; for (i = 16'h1000; i < 16'h3000; i = i + 1) if (dut.aram[i] != 8'h00) n = n + 1;
        $display("SNES aram writes: echo region %0d, elsewhere %0d", aw_echo, aw_other);
        $display("SNES echo-region nonzero bytes %0d, aram writes since last load: see aramw", n);
        $display("SNES pic latest=%02h seq=%0d overruns=%0d av_v60=%0d frames=%0d", dut.fb_latest, dut.fb_seq, dut.fb_over, dut.av_v60, dut.frames);
        vh = 64'hCBF29CE484222325;
        for (i = 0; i < 28672; i = i + 1) for (n = 0; n < 16; n = n + 1) vh = (vh ^ {56'd0, em.fb[dut.fb_latest[1:0] * 32768 + i][8 * n +: 8]}) * 64'h00000100000001B3;
        $display("SNES pichash %016h", vh);
        $display("SNES %s", t8 == 8'hD0 ? "PASS swap" : "FAIL swap");
        $finish;
    end
endmodule
