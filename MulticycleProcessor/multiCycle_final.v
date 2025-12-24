
`timescale 1ns/100ps

   `define ADD  3'b000
   `define SUB  3'b001
   `define SLT  3'b010
   `define SLTU 3'b011
   `define AND  3'b100
   `define XOR  3'b101
   `define OR   3'b110
   `define NOR  3'b111

`default_nettype none

module multi_cycle_mips(

   input wire clk,
   input wire reset,

   // Memory Ports
   output wire  [31:0] mem_addr,
   input  wire  [31:0] mem_read_data,
   output wire  [31:0] mem_write_data,
   output wire         mem_read,
   output wire         mem_write
);

   // Data Path Registers
   reg MRE, MWE;
   reg [31:0] A, B, PC, IR, MDR, MAR;

   // Data Path Control Lines, don't forget, regs are not always register !!
   reg setMRE, clrMRE, setMWE, clrMWE;
   reg Awrt, Bwrt, RFwrt, PCwrt, IRwrt, MDRwrt, MARwrt;

   // Memory Ports Bindings
   assign mem_addr = MAR;
   assign mem_read = MRE;
   assign mem_write = MWE;
   assign mem_write_data = B;

   // Mux & ALU Control Line
   reg [2:0] aluOp;
   reg [1:0] aluSelB;
   reg SgnExt, aluSelA, IorD;
   reg [1:0] RegDst;
  
   reg [31:0] High, Low;
   reg [31:0] BTA;


   //multiplication requrments

   reg [31:0] Multiplicand ;
                           
   reg [5:0]  counter;    
   reg [63:0] Product;
   wire ready;

   wire product_write_enable;
   wire [32:0] adder_output;   

   assign adder_output = {1'b0, Multiplicand} + {1'b0, Product[63:32]} ;
   assign product_write_enable = Product[0];
   assign ready = counter[5];
   
   // my new registers
   reg [1:0] pcsrc;


   reg [2:0]  MemtoReg;

   // Wiring
   wire aluZero;

   wire [31:0] aluResult, RD1, RD2;

   wire [ 4:0] RR1 = IR[25:21];
   wire [ 4:0] RR2 = IR[20:16];

   reg [31:0] WD ;
   reg [ 4:0] WR;

   // Clocked Registers
   always @( posedge clk ) begin
      if( reset )
         PC <= #0.1 32'h00000000;
      else if( PCwrt )
         begin
         case (pcsrc)
         2'b00: PC <= #0.1 A;
         2'b01: PC <= #0.1 {PC[31:28] , IR[25:0], 2'b00};
         2'b10: PC <= #0.1 aluResult;
         2'b11: PC <= #0.1 BTA;
         default : PC <= #0.1 PC;
         endcase
         
         end

      if( Awrt ) A <= #0.1 RD1;
      if( Bwrt ) B <= #0.1 RD2;

      if( MARwrt ) MAR <= #0.1 IorD ? aluResult : PC;

      if( IRwrt ) IR <= #0.1 mem_read_data;
      if( MDRwrt ) MDR <= #0.1 mem_read_data;

      if( reset | clrMRE ) MRE <= #0.1 1'b0;
          else if( setMRE) MRE <= #0.1 1'b1;

      if( reset | clrMWE ) MWE <= #0.1 1'b0;
          else if( setMWE) MWE <= #0.1 1'b1;
      
   end

   // Register File
   reg_file rf(
      .write( RFwrt ),
      .*
   );

   // Sign/Zero Extension
   wire [31:0] SZout = SgnExt ? {{16{IR[15]}}, IR[15:0]} : {16'h0000, IR[15:0]};
   wire [31:0] LUI_r = SZout<<16;

   // ALU-A Mux
   wire [31:0] aluA = aluSelA ? A : PC;

   // ALU-B Mux
   reg [31:0] aluB;

   always @(*)

   begin
   case (MemtoReg)
      3'b000: WD = PC;
      3'b001: WD = MDR;
      3'b010: WD = aluResult;
      3'b011: WD = Low;
      3'b100: WD = High;
      3'b101: WD = LUI_r;
      3'b110: WD = 32'hxxxxxxxx;
      3'b111: WD = 32'hxxxxxxxx;
      default : WD = 32'hxxxxxxxx;
   endcase
   case (aluSelB)
      2'b00: aluB = B;
      2'b01: aluB = 32'h4;
      2'b10: aluB = SZout;
      2'b11: aluB = SZout << 2;
      default : aluB = 32'hxxxxxxxx;
   endcase
   case (RegDst)
      2'b00: WR = IR[20:16];
      2'b01: WR = IR[15:11];
      2'b10: WR = 31;
      2'b11: WR = 32'hxxxxxxxx;
      default : WR = 32'hxxxxxxxx;
   endcase
   
   end

   my_alu alu(
      .A( aluA ),
      .B( aluB ),
      .Op( aluOp ),

      .X( aluResult ),
      .Z( aluZero )
   );


   // Controller Starts Here

   // Controller State Registers
   reg [6:0] state, nxt_state;

   // State Names & Numbers
   localparam
      RESET = 0, FETCH1 = 1, FETCH2 = 2, FETCH3 = 3, DECODE = 4,
      EX_ALU_R = 7, EX_ALU_I = 8,
      EX_LW_1 = 11, EX_LW_2 = 12, EX_LW_3 = 13, EX_LW_4 = 14, EX_LW_5 = 15,
      EX_SW_1 = 21, EX_SW_2 = 22, EX_SW_3 = 23,
      EX_BRA_1 = 25, EX_BRA_2 = 26, 
      EX_jump_j_jal = 27, EX_multu = 28,  EX_mf=29,  EX_LUI = 30, EX_jump_jr_jalr1=31, EX_jump_jr_jalr2 = 32;


   // State Clocked Register 
   always @(posedge clk)
   begin
      if(reset)
         state <= #0.1 RESET;
      else
         state <= #0.1 nxt_state;

      case(state)
       EX_multu: begin
            if(! ready) begin
               nxt_state <= EX_multu;
               counter <= counter + 1;
               Product <= Product >> 1;
            if(product_write_enable)
               Product[63:31] <= adder_output;
            end
            if (ready) begin
               Low <= Product[31:0];
               High <= Product [63:32];
               PrepareFetch;
            end

         end
      endcase
   end

   task PrepareFetch;
      begin
         IorD = 0;
         setMRE = 1;
         MARwrt = 1;
         nxt_state = FETCH1;
      end
   endtask

   // State Machine Body Starts Here
   always @( * ) begin



      SgnExt = 'bx; IorD = 'bx;
      MemtoReg = 'bx; RegDst = 'bx;
      aluSelA = 'bx; aluSelB = 'bx; aluOp = 'bx;
      pcsrc = 'bx;

      PCwrt = 0;
      Awrt = 0; Bwrt = 0;
      RFwrt = 0; IRwrt = 0;
      MDRwrt = 0; MARwrt = 0;
      setMRE = 0; clrMRE = 0;
      setMWE = 0; clrMWE = 0;

      case(state)

         RESET:
            PrepareFetch;

         FETCH1:
            nxt_state = FETCH2;

         FETCH2:
            nxt_state = FETCH3;

         FETCH3: begin
            IRwrt = 1;
            PCwrt = 1;
            pcsrc = 2'b10;
            clrMRE = 1;
            aluSelA = 0;
            aluSelB = 2'b01;
            aluOp = `ADD;
            nxt_state = DECODE;
         end

         DECODE: begin
            Awrt = 1;
            Bwrt = 1;
            case( IR[31:26] )
               6'b000_000:             // R-format
                  case( IR[5:3] )
                     3'b000: ;
                     3'b001:   //jalr and jr
                              nxt_state = EX_jump_jr_jalr1;
                     3'b010: nxt_state = EX_mf;
                     3'b011: begin
                              nxt_state = EX_multu;
                              Multiplicand = #0.1 RD1;
                              counter <= 0 ;
                              Product[31:0] = #0.1 RD2;
                              Product[63:32] = 0;
                              
                              end
                     3'b100: nxt_state = EX_ALU_R;
                     3'b101: nxt_state = EX_ALU_R;
                     3'b110: ;
                     3'b111: ;
                  endcase

               6'b001_000,             // addi
               6'b001_001,             // addiu
               6'b001_010,             // slti
               6'b001_011,             // sltiu
               6'b001_100,             // andi
               6'b001_101,             // ori
               6'b001_110:             // xori
                  nxt_state = EX_ALU_I;
               6'b001_111:             // lui
                  nxt_state = EX_LUI;

               6'b100_011:              //lw
                  nxt_state = EX_LW_1;

               6'b101_011:                  //sw
                  nxt_state = EX_SW_1;

               6'b000_100,
               6'b000_101:begin               //branch eq and neq
                  nxt_state = EX_BRA_1;
                  aluSelA = 0;
                  aluSelB = 2'b11;
                  SgnExt = 1;
               
                  aluOp = `ADD;
                  BTA = aluResult;
                 end
               6'b000_010,
               6'b000_011: begin   //jal and j
                  nxt_state = EX_jump_j_jal;
                  pcsrc = 2'b01;
                   PCwrt =1;
                  case (IR[28:26])
                     3'b011: begin 
                        RegDst = 2'b10;
                        MemtoReg = 3'b000;
                        RFwrt = 1;
                     end
                  endcase
               end

            endcase
         end

         EX_jump_j_jal : begin
            PrepareFetch;
         end
         EX_jump_jr_jalr1: begin
            nxt_state = EX_jump_jr_jalr2;
             pcsrc = 2'b00;
            PCwrt = 1;
            case(IR[2:0])
            3'b001: begin
               RegDst = 2'b10;
               MemtoReg = 3'b000;
               RFwrt =1;
            end
            endcase
         end
         EX_jump_jr_jalr2: begin
               PrepareFetch;
         end

         
         EX_mf : begin
            PrepareFetch;
            RegDst = 2'b01;
            RFwrt = 1;
            case(IR[2:0])
            3'b000: MemtoReg = 3'b100;

            3'b010: MemtoReg = 3'b011;
  
         endcase

         end

         EX_ALU_R: begin
            PrepareFetch;
            MemtoReg = 3'b010;
            RegDst = 2'b01;
            aluSelA = 1;
            aluSelB = 2'b00;
            RFwrt = 1;
            case(IR[5:0])
               6'b100000, 
               6'b100001: aluOp = `ADD ; 
               6'b100010,
               6'b100011: aluOp = `SUB ; 
               6'b100100: aluOp = `AND ; 
               6'b100101: aluOp = `OR ; 
               6'b100110: aluOp = `XOR ; 
               6'b100111: aluOp = `NOR ; 
               6'b101010: aluOp = `SLT ; 
               6'b101011: aluOp = `SLTU ; 
            endcase

         end

         EX_ALU_I: begin
            case(IR[28:26])
               3'b000: begin 
                  aluOp = `ADD;
                  SgnExt = 1;
                  end
               3'b001: begin 
                  aluOp = `ADD;
                  SgnExt = 1;
                  end
               3'b010: begin 
                  aluOp = `SLT;
                  SgnExt = 1;
                  end
               3'b011: begin 
                  aluOp = `SLTU;
                  SgnExt = 1;           //get sign extended
                  end
               3'b100: begin 
                  aluOp = `AND;
                  SgnExt = 0;
                  end
               3'b101: begin 
                  aluOp = `OR;
                  SgnExt = 0;
                  end
               3'b110: begin 
                  aluOp = `XOR;
                  SgnExt = 0;
                  end
               default:begin
                   aluOp = 32'hxxxxxxxx;
                   SgnExt = 1'bx;
                   end
            endcase
            aluSelA = 1;
            aluSelB = 2'b10;
            MemtoReg = 3'b010;
            RegDst = 2'b00;
            RFwrt = 1;
            PrepareFetch;
         end

         EX_LUI: begin
            PrepareFetch;
            SgnExt = 0;
            MemtoReg = 3'b101;
            RegDst = 2'b00;
            RFwrt = 1;

         end

         EX_LW_1: begin
            aluSelB = 2'b10;
            aluSelA = 1;
            aluOp = `ADD;
            IorD = 1 ;
            MARwrt = 1;
            setMRE = 1;
            nxt_state = EX_LW_2;
            
         end
         EX_LW_2: begin
            nxt_state = EX_LW_3;
         end
         EX_LW_3: begin
            nxt_state = EX_LW_4;
         end
         EX_LW_4: begin
            MDRwrt = 1;
            clrMRE = 1;
            nxt_state = EX_LW_5;
         end
         EX_LW_5: begin
            MemtoReg = 3'b001;
            RegDst = 2'b00;
            RFwrt = 1;
            PrepareFetch;
         end
         EX_SW_1: begin
            aluSelA = 1;
            aluOp = `ADD;
            aluSelB = 2'b10;
            SgnExt = 1;
            IorD = 1;
            MARwrt = 1;
            nxt_state = EX_SW_2;
         end
         EX_SW_2: begin
            setMWE = 1;
            nxt_state = EX_SW_3;
         end
         EX_SW_3: begin
            clrMWE = 1;
            PrepareFetch;
         end

         EX_BRA_1: begin
            nxt_state = EX_BRA_2;
            aluSelA = 1;
            aluSelB = 2'b00;
            aluOp = `SUB;
            pcsrc = 2'b11;
            case(IR[28:26])
               3'b100: PCwrt = aluZero?  1 : 0 ;
               3'b101: PCwrt = aluZero?  0 : 1 ;
            endcase
         end
         EX_BRA_2 : begin
            PrepareFetch;
         end

      

      endcase

   end

endmodule

//==============================================================================

module my_alu(
   input wire  [2:0] Op,
   input wire  [31:0] A,
   input wire  [31:0] B,

   output wire [31:0] X,
   output wire        Z
);

   wire sub = Op != `ADD;

   wire [31:0] bb = sub ? ~B : B;

   wire [32:0] sum = A + bb + sub;

   wire sltu = ! sum[32];

   wire v = sub ? 
        ( A[31] != B[31] && A[31] != sum[31] )
      : ( A[31] == B[31] && A[31] != sum[31] );

   wire slt = v ^ sum[31];

   reg [31:0] x;

   always @( * )
      case( Op )
         `ADD : x = sum;
         `SUB : x = sum;
         `SLT : x = slt;
         `SLTU: x = sltu;
         `AND : x =   A & B;
         `OR  : x =   A | B;
         `NOR : x = ~(A | B);
         `XOR : x =   A ^ B;
         default : x = 32'hxxxxxxxx;
      endcase

   assign #2 X = x;
   assign #2 Z = x == 32'h00000000;

endmodule

//==============================================================================

module reg_file(
   input  wire clk,
   input  wire write,
   input  wire [4:0] WR,
   input  wire [31:0] WD,
   input  wire [4:0] RR1,
   input  wire [4:0] RR2,
   output wire [31:0] RD1,
   output wire [31:0] RD2
);

   reg [31:0] rf_data [0:31];

   assign #2 RD1 = rf_data[ RR1 ];
   assign #2 RD2 = rf_data[ RR2 ];   

   always @( posedge clk ) begin
      if ( write )
         rf_data[ WR ] <= WD;

      rf_data[0] <= 32'h00000000;
   end

endmodule

//==============================================================================
