// ============================================================
// tb_traffic_light.v  —  Self-checking testbench
// ============================================================
`timescale 1ns / 1ps

module tb_traffic_light;

    reg        clk_1hz;
    reg        rst;
    reg        emergency;
    reg        ped_req;
    reg        dense_ns;
    reg        dense_ew;

    wire [1:0] red, yellow, green;
    wire       ped_walk;
    wire [3:0] state_out;
    wire [4:0] timer_out;

    traffic_light_fsm dut (
        .clk_1hz(clk_1hz), .rst(rst),
        .emergency(emergency), .ped_req(ped_req),
        .dense_ns(dense_ns), .dense_ew(dense_ew),
        .red(red), .yellow(yellow), .green(green),
        .ped_walk(ped_walk), .state_out(state_out), .timer_out(timer_out)
    );

    // State names
    function [88:0] sname;
        input [3:0] s;
        case(s)
            4'd0: sname = "EMERGENCY ";
            4'd1: sname = "NS_GREEN  ";
            4'd2: sname = "NS_YELLOW ";
            4'd3: sname = "NS_DENSE  ";
            4'd4: sname = "EW_GREEN  ";
            4'd5: sname = "EW_YELLOW ";
            4'd6: sname = "EW_DENSE  ";
            4'd7: sname = "PEDESTRIAN";
            default: sname = "UNKNOWN   ";
        endcase
    endfunction

    // 1 Hz clock
    initial clk_1hz = 0;
    always #5 clk_1hz = ~clk_1hz;

    // tick N posedges
    task tick; input integer n; integer i;
        begin for(i=0;i<n;i=i+1) @(posedge clk_1hz); #1; end
    endtask

    integer errors = 0;

    task assert_state; input [3:0] exp;
        begin
            if (state_out !== exp) begin
                $display("FAIL [t=%0t] Expected %-10s got %-10s  timer=%0d",
                         $time, sname(exp), sname(state_out), timer_out);
                errors = errors + 1;
            end else
                $display("PASS [t=%0t] State=%-10s  timer=%0d",
                         $time, sname(state_out), timer_out);
        end
    endtask

    // Conflict checker
    always @(posedge clk_1hz)
        if (green[1] & green[0]) begin
            $display("FAIL [t=%0t] CONFLICT both green!", $time); errors=errors+1;
        end

    // ──────────────────────────────────────────────────────────
    // Timer analysis:
    //   After reset (rst=0), timer=T_GREEN=10, loaded at next clk.
    //   State transitions when timer hits 0.
    //   Loading new state happens same cycle as timer==0.
    //   After N ticks with timer starting at T, timer reaches 0 at tick N.
    //   NS_GREEN:  T=10, transitions after 11 ticks
    //   NS_YELLOW: T=3,  transitions after 4 ticks
    //   EW_GREEN:  T=10, transitions after 11 ticks
    //   EW_YELLOW: T=3,  transitions after 4 ticks
    //   NS_DENSE:  T=5,  transitions after 6 ticks
    //   PEDESTRIAN:T=8,  transitions after 9 ticks
    // ──────────────────────────────────────────────────────────

    initial begin
        rst=1; emergency=0; ped_req=0; dense_ns=0; dense_ew=0;
        tick(3); rst=0; tick(1);

        // TEST 1: After reset -> NS_GREEN
        $display("\n--- TEST 1: Reset -> NS_GREEN ---");
        assert_state(4'd1);

        // TEST 2: NS_GREEN expires after 11 ticks -> NS_YELLOW
        $display("\n--- TEST 2: NS_GREEN -> NS_YELLOW ---");
        tick(11);
        assert_state(4'd2);

        // TEST 3: NS_YELLOW (T=3) -> EW_GREEN after 4 ticks
        $display("\n--- TEST 3: NS_YELLOW -> EW_GREEN ---");
        tick(4);
        assert_state(4'd4);

        // TEST 4: Emergency preemption
        $display("\n--- TEST 4: Emergency preemption ---");
        tick(2); emergency=1; tick(1);
        assert_state(4'd0);
        if (red !== 2'b11) begin
            $display("FAIL: all-red not set, red=%b", red); errors=errors+1;
        end else $display("PASS: all-red confirmed");
        tick(5); emergency=0; tick(1);
        assert_state(4'd1);
        $display("PASS: emergency cleared -> NS_GREEN");

        // TEST 5: Pedestrian crossing
        // Press ped during NS_GREEN, should serve after NS_YELLOW
        $display("\n--- TEST 5: Pedestrian crossing ---");
        ped_req=1; tick(1); ped_req=0;
        tick(10);   // remaining NS_GREEN (started fresh, timer=10)
        assert_state(4'd2);  // NS_YELLOW
        tick(4);    // NS_YELLOW expires
        assert_state(4'd7);  // PEDESTRIAN
        if (!ped_walk) begin
            $display("FAIL: ped_walk not asserted"); errors=errors+1;
        end else $display("PASS: ped_walk asserted");
        tick(9);    // PEDESTRIAN (T=8) expires
        assert_state(4'd1);

        // TEST 6: Dense NS -> NS_DENSE extension
        $display("\n--- TEST 6: Dense NS extra green ---");
        dense_ns=1;
        tick(11);   // NS_GREEN expires -> NS_DENSE (because dense_ns=1)
        assert_state(4'd3);
        tick(6);    // NS_DENSE (T=5) expires -> NS_YELLOW
        assert_state(4'd2);
        dense_ns=0;

        // TEST 7: Dense EW -> EW_DENSE extension
        $display("\n--- TEST 7: Dense EW extra green ---");
        tick(4);    // NS_YELLOW -> EW_GREEN
        assert_state(4'd4);
        dense_ew=1;
        tick(11);   // EW_GREEN expires -> EW_DENSE
        assert_state(4'd6);
        tick(6);    // EW_DENSE expires -> EW_YELLOW
        assert_state(4'd5);
        dense_ew=0;

        // TEST 8: Emergency overrides ped+dense
        $display("\n--- TEST 8: Emergency overrides ped+dense ---");
        tick(4);    // EW_YELLOW -> NS_GREEN
        ped_req=1; dense_ns=1; tick(1); ped_req=0;
        emergency=1; tick(1);
        assert_state(4'd0);
        emergency=0; dense_ns=0; tick(1);
        assert_state(4'd1);
        $display("PASS: emergency wins over ped+dense");

        $display("\n============================================");
        if (errors==0) $display("ALL TESTS PASSED");
        else           $display("%0d TESTS FAILED", errors);
        $display("============================================\n");
        $finish;
    end

    initial begin
        $dumpfile("tb_traffic_light.vcd");
        $dumpvars(0, tb_traffic_light);
    end

    initial begin #500000; $display("TIMEOUT"); $finish; end
endmodule
