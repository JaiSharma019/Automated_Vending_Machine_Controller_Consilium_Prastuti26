`timescale 1ns/1ps

module top_tb;

reg clk = 0;
reg reset = 1;
reg C10 = 0;
reg C20 = 0;
reg BA = 0;
reg BB = 0;
reg BC = 0;

wire DA, DB, DC;
wire INS;
wire [7:0] CHANGE;

top uut (
    .reset(reset),
    .clk(clk),
    .coin_10(C10),
    .coin_20(C20),
    .BTN_A(BA),
    .BTN_B(BB),
    .BTN_C(BC),
    .dispense_A(DA),
    .dispense_B(DB),
    .dispense_C(DC),
    .insufficient(INS),
    .change(CHANGE)
);

always #5 clk = ~clk; // Clock

initial begin // Test case 1: One ₹20 coin entered for product A => Change = 10; Insufficient = 0
    #17 reset = 0;
    #5 C20 = 1;
    #5 C20 = 0;
    #5 BA = 1;
    
    #202 $finish;
end

// initial begin // Test case 2: Two transactions, product A with ₹20 coin => Change = 10; another product B with one ₹20 and other ₹10 coin => Change = 15; Insufficient = 0
//     #17 reset = 0;
//     #5 C20 = 1;
//     #5 C20 = 0;
//     #5 BA = 1;
//     #25 reset = 1; BA = 0; BB = 0; BC = 0;
//     #10 reset = 0;
//     #5 C20 = 1;
//     #5 C20 = 0;
//     #10
//     #5 C10 = 1;
//     #5 C10 = 0;
//     #5 BB = 1;
//     #202 $finish;
// end

// initial begin // Test case 3: One ₹10 coin entered for product C => Change = 0; Insufficient = 1
//     #17 reset = 0;
//     #5 C10 = 1;
//     #5 C10 = 0;
//     #5 BC = 1;
//     #202 $finish;
// end

initial begin 
    $dumpfile("dump.vcd");
    $dumpvars(0, top_tb);
end

initial begin 
    $monitor($time, " DA=%d, DB=%d, DC=%d, INS=%d, CHANGE=%d, C10=%d, C20=%d, BA=%d, BB=%d, BC=%d, CE=%d, SB=%d, EB=%d, VI=%d, CV=%d, CU=%b, price=%d, CVD=%d, bal=%d, Q=%d, D=%d \n", uut.dispense_A, uut.dispense_B, uut.dispense_C, uut.insufficient, uut.change, uut.coin_10, uut.coin_20, uut.BTN_A, uut.BTN_B, uut.BTN_C, uut.coin_event, uut.select_button, uut.enough_balance, uut.valid_input, uut.coin_value, uut.change_units, uut.price, uut.change_valid, uut.balance, uut.Q, uut.D);
end

endmodule