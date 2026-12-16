`default_nettype none
module de2_vending(input wire CLOCK_50, input wire [3:0] KEY, input wire [5:0] SW,
 output wire [6:0] HEX0,HEX1,HEX2,HEX3,HEX4,HEX5,HEX6,HEX7,
 output wire [3:0] LEDR, output wire [4:0] LEDG,
 output wire [7:0] LCD_DATA, output wire LCD_EN,LCD_RS,LCD_RW,LCD_ON);
 wire [2:0] pulse;
 debouncer k1(CLOCK_50,KEY[0],KEY[1],pulse[0]);
 debouncer k2(CLOCK_50,KEY[0],KEY[2],pulse[1]);
 debouncer k3(CLOCK_50,KEY[0],KEY[3],pulse[2]);
 reg [5:0] sw0,sw1;
 always @(posedge CLOCK_50) begin sw0<=SW; sw1<=sw0; end
 wire [3:0] balance,returned,err;
 wire [2:0] sa,sb,sc,state;
 wire [1:0] product;
 wire promo_locked, refund;
 vending_core core(CLOCK_50,KEY[0],sw1[1:0],sw1[3:2],sw1[4],sw1[5],pulse[0],pulse[1],pulse[2],
 balance,returned,sa,sb,sc,state,err,product,promo_locked,refund);
 wire [3:0] price = sw1[1:0]==3 ? 0 : (sw1[1:0]+4'd3) - ((state==0 ? sw1[4] : promo_locked) ? 1'b1 : 1'b0);
 wire [3:0] shown = state==3 ? returned : price;
 wire [3:0] stock = sw1[1:0]==0 ? sa : sw1[1:0]==1 ? sb : sw1[1:0]==2 ? sc : 0;
 function [6:0] seg(input [3:0] n);
 begin case(n)
 0:seg=7'b1000000;1:seg=7'b1111001;2:seg=7'b0100100;3:seg=7'b0110000;4:seg=7'b0011001;
 5:seg=7'b0010010;6:seg=7'b0000010;7:seg=7'b1111000;8:seg=7'b0000000;9:seg=7'b0010000;default:seg=7'b0111111;
 endcase end endfunction
 assign HEX0=seg(balance%10), HEX1=seg(balance/10), HEX2=seg(shown%10),HEX3=seg(shown/10),
 HEX4=seg(stock%10), HEX5=seg(stock/10), HEX6=7'b1111111, HEX7=7'b1111111;
 assign LEDR={state==4,sc==0,sb==0,sa==0};
 assign LEDG={state==5,(state==0 ? sw1[4]:promo_locked), (state==2 && product==2),(state==2 && product==1),(state==2 && product==0)};
 lcd_vending lcd(CLOCK_50,KEY[0],state,product,sw1[1:0],price,stock,balance,returned,refund,err,LCD_DATA,LCD_EN,LCD_RS,LCD_RW,LCD_ON);
endmodule

module debouncer(input wire clk,rst_n,key_n,output reg pulse);
 reg [1:0] sync; reg stable; reg [20:0] count;
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin sync<=2'b11; stable<=1; count<=0; pulse<=0; end
  else begin sync<={sync[0],key_n}; pulse<=0;
   if(sync[1]==stable) count<=0;
   else if(count==21'd999999) begin stable<=sync[1]; count<=0; if(!sync[1]) pulse<=1; end
   else count<=count+1'b1;
  end
 end
endmodule

// HD44780 write-only 8-bit bus. Clock-enable phases last 5 ms.
module lcd_vending #(parameter integer PAGE_CYCLES=100000000)(input wire clk,rst_n, input wire [2:0] state,input wire [1:0] product,sel,
 input wire [3:0] price,stock,bal,ret,input wire refund,input wire [3:0] err,
 output reg [7:0] data,output reg en,rs,output wire rw,on);
 reg [18:0] count; reg [21:0] startup; reg [5:0] index; reg [1:0] stage; reg [127:0] line1,line2;
 reg [26:0] page_count; reg [1:0] menu_page; reg [1:0] previous_sel;
 wire [7:0] price_ones=8'd48+price;
 wire [7:0] stock_ones=8'd48+stock;
 assign rw=0; assign on=1;
 // Start with the product-name page each time the selected menu changes.
 // Cycle branding, product name and price/stock with a 2-second enable.
 always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin page_count<=0; menu_page<=0; previous_sel<=0; end
  else begin
   previous_sel<=sel;
   if (sel!=previous_sel || (state!=0 && state!=1)) begin page_count<=0;menu_page<=0;end
   else if(page_count==PAGE_CYCLES-1) begin page_count<=0;menu_page<=(menu_page==2 ? 0 : menu_page+1'b1);end
   else page_count<=page_count+1'b1;
  end
 end
 always @* begin
  line1="VLSI GROUP E    "; line2="PILIH PRODUK    ";
  case(state)
   0,1: begin
      if(sel==3) begin line1="PILIH PRODUK    ";line2="PILIH A B C     ";end
      else if(menu_page==0) begin line1="VLSI GROUP E    ";line2="VENDING MACHINE ";end
      else if(menu_page==1) begin
       line1="MENU            ";
       case(sel)
        0:line2="A BISKUIT       ";
        1:line2="B TEH           ";
        2:line2="C COKELAT       ";
        default:line2="PILIH A B C     ";
       endcase
      end else begin
       line1={"HARGA ",price_ones,"K        "};
       line2={"STOK ",stock_ones,"          "};
      end
   end
   2: begin line1="TERIMA KASIH    ";case(product) 0:line2="AMBIL BISKUIT   ";1:line2="AMBIL TEH       ";default:line2="AMBIL COKELAT   ";endcase end
   3: begin if(refund) line1="REFUND      00K "; else line1="KEMBALIAN   00K ";line1[31:24]=8'd48+(ret/10);line1[23:16]=8'd48+(ret%10);line2="TRANSAKSI SELESA";end
   4: begin line1="TRANSAKSI ERROR "; case(err) 11:line2="PILIHAN INVALID ";12:line2="SALDO KURANG    ";13:line2="STOK HABIS      ";14:line2="UANG INVALID    ";default:line2="SALDO MAKSIMUM  ";endcase end
   5: begin line1="MODE SERVIS     ";line2="KEY2: ISI STOK  ";end
   default: begin end
  endcase
 end
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin count<=0;startup<=0;index<=0;stage<=0;data<=0;en<=0;rs<=0;end
  else if(startup<22'd1999999) startup<=startup+1'b1;
  else if(count<19'd249999) count<=count+1'b1;
  else begin count<=0; case(stage)
    0: begin en<=0; rs<=0; if(index<3) begin case(index) 0:data<=8'h38;1:data<=8'h0c;default:data<=8'h06;endcase end
      else if(index==3) data<=8'h80;
      else if(index<20) begin data<=line1[127-(index-4)*8 -: 8];rs<=1;end
      else if(index==20) data<=8'hc0;
      else begin data<=line2[127-(index-21)*8 -: 8];rs<=1;end
      stage<=1; end
    1: begin en<=1;stage<=2;end
    default: begin en<=0; stage<=0; if(index==36) index<=3; else index<=index+1'b1; end
   endcase end
 end
endmodule
`default_nettype wire
