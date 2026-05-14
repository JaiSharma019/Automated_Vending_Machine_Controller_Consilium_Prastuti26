`timescale 1ns/1ps

module top #(
    parameter A = 10,
    parameter B = 15,
    parameter C = 20,
    parameter COIN_10 = 10,
    parameter COIN_20 = 20,
    parameter IDLE = 0,
    parameter COIN_INSERT = 1,
    parameter SELECT = 2,
    parameter DISPENSE = 3
) (
    input reset,
    input clk,
    input coin_10, coin_20,
    input BTN_A, BTN_B, BTN_C,
    output reg dispense_A, dispense_B, dispense_C,
    output reg insufficient,
    output reg [7:0] change
);

    localparam A_RED = A/5;
    localparam B_RED = B/5;
    localparam C_RED = C/5;
    localparam COIN10_RED = COIN_10/5;
    localparam COIN20_RED = COIN_20/5;

    wire coin_event;
    wire select_button;
    wire enough_balance;

    wire valid_input;
    reg invalid;
    reg [3:0] coin_value, change_units;
    wire [2:0] price;
    wire change_valid;
    
    reg [3:0] balance, next_balance;
    reg [2:0] Q, D;

    assign valid_input = coin_10 ^ coin_20;
    assign coin_event = coin_10 | coin_20;
    assign select_button = BTN_A | BTN_B | BTN_C;
    assign price = {BTN_C, BTN_A|BTN_B, BTN_B};
    assign enough_balance = (balance >= price); 
    assign change_valid = (balance > price); 

    always @(posedge clk) begin
        if (reset) begin 
            Q <= IDLE;
            // D <= IDLE;
            balance <= 0;
            // next_balance <= 0;
            coin_value <= 0;
            change_units <= 0;
            change <= 0;
            insufficient <= 0;
            dispense_A <= 0;
            dispense_B <= 0;
            dispense_C <= 0;
        end
        else begin 
            Q <= D;
            balance <= next_balance;
            if (coin_event && Q==IDLE) begin 
                    if (valid_input) begin 
                        if (coin_10) coin_value <= COIN10_RED;
                        else if (coin_20) coin_value <= COIN20_RED;
                        invalid <= 0;
                    end
                    else begin 
                        coin_value <= 0;
                        invalid <= 1;
                    end
                   
                    // D = COIN_INSERT;
                end
        end
    end


    always @(*) begin

        D = Q;
        next_balance = balance;
        // coin_value = 0;

        // dispense_A = 0;
        // dispense_B = 0;
        // dispense_C = 0;
 
            case (Q) 
            IDLE: begin 

                if (coin_event) begin 
                    // if (coin_10) coin_value = COIN10_RED;
                    // else if (coin_20) coin_value = COIN20_RED;
                    D = COIN_INSERT;
                end
                else D = IDLE;
            end

            COIN_INSERT: begin 
                // if (coin_10) coin_value = COIN10_RED;
                // else if (coin_20) coin_value = COIN20_RED;

                if(coin_value != 0 && !invalid) begin 
                    
                    if (balance + coin_value <= 12) next_balance = balance + coin_value;
                    // else balance = balance + coin_value;
                end
                // else begin 
                //     coin_value = 0;
                // end
                if (select_button) D = SELECT;
                else D = IDLE;
            end

            SELECT: begin 
                if (change_valid) begin 
                    change_units = balance - price;
                end
                if (enough_balance) D = DISPENSE;
                else begin 
                    insufficient = 1;
                    D = IDLE;
                end
            end

            DISPENSE: begin 
                dispense_A = BTN_A;
                dispense_B = BTN_B;
                dispense_C = BTN_C;
                // change = {1'b0, change_units[3:1], 1'b0, change_units[0], 1'b0, change_units[0]}; // Multiplication of 5
                change = (change_units << 2) + change_units;
                D = IDLE;
            end
            endcase
        end

    
endmodule