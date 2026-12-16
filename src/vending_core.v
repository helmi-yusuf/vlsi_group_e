`default_nettype none
// One-cycle commands; currency and price in units of Rp1,000.
module vending_core #(parameter integer CLOCK_HZ=50000000)(
 input wire clk, rst_n, input wire [1:0] selection, denomination,
 input wire promo, service, insert, buy, cancel,
 output reg [3:0] balance, returned, output reg [2:0] stock_a,stock_b,stock_c,
 output reg [2:0] state, output reg [3:0] error_code,
 output reg [1:0] dispensed, output reg promo_locked, output reg was_refund
);
 localparam IDLE=0, PAYMENT=1, DISPENSE=2, RETURNING=3, ERROR=4, SERVICE=5;
 reg [31:0] cycles;
 reg [5:0] idle_seconds;
 reg [2:0] phase_seconds;
 reg [1:0] last_selection;
 wire [3:0] money = denomination==0 ? 1 : denomination==1 ? 2 : denomination==2 ? 5 : 0;
 wire [3:0] normal_price = selection==0 ? 3 : selection==1 ? 4 : selection==2 ? 5 : 0;
 wire active_promo = (state==IDLE) ? promo : promo_locked;
 wire [3:0] price = normal_price==0 ? 0 : normal_price - (active_promo ? 1'b1 : 1'b0);
 wire [2:0] selected_stock = selection==0 ? stock_a : selection==1 ? stock_b : selection==2 ? stock_c : 0;
 wire sec_tick = cycles == CLOCK_HZ-1;
 always @(posedge clk or negedge rst_n) begin
   if (!rst_n) begin
     balance<=0; returned<=0; stock_a<=5; stock_b<=5; stock_c<=5; state<=IDLE;
     error_code<=0; dispensed<=0; promo_locked<=0; was_refund<=0;
     cycles<=0; idle_seconds<=0; phase_seconds<=0; last_selection<=0;
   end else begin
     if (sec_tick) cycles<=0; else cycles<=cycles+1'b1;
     last_selection<=selection;
     if ((state==PAYMENT || state==ERROR) && sec_tick && idle_seconds<30) idle_seconds<=idle_seconds+1'b1;
     if ((state==DISPENSE || state==RETURNING || state==ERROR) && sec_tick) phase_seconds<=phase_seconds+1'b1;
     // timeout > cancel > buy > insert, including while the error is displayed.
     if ((state==PAYMENT || state==ERROR) && balance!=0 && sec_tick && idle_seconds==29) begin
       returned<=balance; balance<=0; state<=RETURNING; was_refund<=1; phase_seconds<=0; idle_seconds<=0;
     end else if ((state==PAYMENT || state==ERROR) && balance!=0 && cancel) begin
       returned<=balance; balance<=0; state<=RETURNING; was_refund<=1; phase_seconds<=0; idle_seconds<=0;
     end else case (state)
       IDLE: begin
         returned<=0; idle_seconds<=0; phase_seconds<=0; error_code<=0;
         if (service) state<=SERVICE;
         else if (insert) begin
           if (money==0) begin error_code<=14; state<=ERROR; end
           else begin balance<=money; promo_locked<=promo; state<=PAYMENT; end
         end else if (buy) begin error_code<=12; state<=ERROR; end
       end
       PAYMENT: begin
         if (selection!=last_selection) idle_seconds<=0;
         if (buy) begin
           if (normal_price==0) begin error_code<=11; phase_seconds<=0; state<=ERROR; end
           else if (selected_stock==0) begin error_code<=13; phase_seconds<=0; state<=ERROR; end
           else if (balance<price) begin error_code<=12; phase_seconds<=0; state<=ERROR; end
           else begin
             case(selection) 0:stock_a<=stock_a-1'b1; 1:stock_b<=stock_b-1'b1; 2:stock_c<=stock_c-1'b1; endcase
             dispensed<=selection; returned<=balance-price; balance<=0; was_refund<=0; phase_seconds<=0; state<=DISPENSE;
           end
         end else if (insert) begin
           if (money==0) begin error_code<=14; phase_seconds<=0; state<=ERROR; end
           else if ({1'b0,balance}+{1'b0,money}>15) begin error_code<=15; phase_seconds<=0; state<=ERROR; end
           else begin balance<=balance+money; idle_seconds<=0; end
         end
       end
       ERROR: if (sec_tick && phase_seconds>=0) begin phase_seconds<=0; error_code<=0; state<=balance==0 ? IDLE : PAYMENT; end
       DISPENSE: if (sec_tick && phase_seconds==1) begin phase_seconds<=0; if (returned!=0) state<=RETURNING; else state<=IDLE; end
       RETURNING: if (sec_tick && phase_seconds==2) begin phase_seconds<=0; returned<=0; state<=IDLE; end
       SERVICE: if (!service) state<=IDLE; else if (buy) begin stock_a<=5; stock_b<=5; stock_c<=5; end
       default: state<=IDLE;
     endcase
   end
 end
endmodule
`default_nettype wire
