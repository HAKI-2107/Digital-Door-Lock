`timescale 1ns / 1ps

module tb_digital_door_lock_zedboard;

    // Testbench Stimulus Signals
    reg        clk;
    reg        reset_n;
    reg        door_sensor;
    reg        enter_button;
    reg  [1:0] pass_digit1;
    reg  [1:0] pass_digit2;

    // Monitored Output Signals
    wire       door_lock;
    wire       GREEN_LED;
    wire       RED_LED;
    wire [3:0] status_leds;

    // 100 MHz Clock Period (10 ns)
    localparam CLK_PERIOD = 10;

    // Instantiate Unit Under Test (UUT)
    digital_door_lock_zedboard uut (
        .clk(clk),
        .reset_n(reset_n),
        .door_sensor(door_sensor),
        .enter_button(enter_button),
        .pass_digit1(pass_digit1),
        .pass_digit2(pass_digit2),
        .door_lock(door_lock),
        .GREEN_LED(GREEN_LED),
        .RED_LED(RED_LED),
        .status_leds(status_leds)
    );

    // 100 MHz Clock Generator (50% duty cycle)
    always #(CLK_PERIOD / 2) clk = ~clk;

    initial begin
        // ------------------------------------------------
        // 1. Initialize Inputs & Assert Reset
        // ------------------------------------------------
        clk          = 1'b0;
        reset_n      = 1'b0; // Active-low reset asserted
        door_sensor  = 1'b0;
        enter_button = 1'b0;
        pass_digit1  = 2'b00;
        pass_digit2  = 2'b00;

        #(CLK_PERIOD * 5);
        reset_n = 1'b1;     // Release reset
        #(CLK_PERIOD * 5);

        // Verification: System should be in LOCKED_IDLE (status_leds == 4'b0001, door_lock == 0)

        // ------------------------------------------------
        // 2. Door Sensor Detects Presence -> ENTER_PASS
        // ------------------------------------------------
        door_sensor = 1'b1;
        #(CLK_PERIOD * 5);
        // Verification: RED_LED is ON, status_leds == 4'b0010

        // ------------------------------------------------
        // 3. Test Invalid Combination ("11", "01") -> WRONG_PASS
        // ------------------------------------------------
        pass_digit1  = 2'b11;
        pass_digit2  = 2'b01;
        enter_button = 1'b1;
        #(CLK_PERIOD * 2);
        enter_button = 1'b0;
        #(CLK_PERIOD * 10);
        // Verification: status_leds == 4'b0100 (WRONG_PASS), door_lock remains 0

        // ------------------------------------------------
        // 4. Test Valid Combination ("01", "10") -> UNLOCKED
        // ------------------------------------------------
        pass_digit1  = 2'b01;
        pass_digit2  = 2'b10;
        enter_button = 1'b1;
        #(CLK_PERIOD * 2);
        enter_button = 1'b0;
        #(CLK_PERIOD * 20);
        // Verification: door_lock == 1, status_leds == 4'b1000, GREEN_LED active

        // ------------------------------------------------
        // 5. Door Closes / Sensor Clears -> Return to LOCKED_IDLE
        // ------------------------------------------------
        door_sensor = 1'b0;
        #(CLK_PERIOD * 10);
        // Verification: door_lock drops back to 0, status_leds == 4'b0001

        $display("Simulation completed successfully.");
        $finish;
    end

endmodule