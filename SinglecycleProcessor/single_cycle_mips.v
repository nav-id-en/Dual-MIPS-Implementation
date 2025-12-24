//===============================================================================
//
//			Navid najafi & 402102602
//
//			Implemented Instructions are:
//			R format:  add(u), sub(u), and, or, xor, nor, slt, sltu;
//			I format:  beq, bne, lw, sw, addi(u), slti, sltiu, andi, ori, xori, lui.
//
//===============================================================================

`timescale 1ns/1ns

   `define ADD  4'h0
   `define SUB  4'h1
   `define SLT  4'h2
   `define SLTU 4'h3
   `define AND  4'h4
   `define OR   4'h5
   `define NOR  4'h6
   `define XOR  4'h7
   `define LUI  4'h8
   // R_type Function Define
   `define R_type    6'h0
   `define F_add     6'h20
   `define F_addu    6'h21
   `define F_sub     6'h22
   `define F_subu    6'h23
   `define F_and     6'h24
   `define F_or      6'h25
   `define F_xor     6'h26
   `define F_nor     6'h27
   `define F_slt     6'h2A
   `define F_sltu    6'h2B

   // I_type and J_type
   `define OP_beq    6'h4
   `define OP_bnq    6'h5
   `define OP_addi   6'h8
   `define OP_addiu  6'h9
   `define OP_slti   6'hA
   `define OP_sltiu  6'hB
   `define OP_andi   6'hC
   `define OP_ori    6'hD
   `define OP_xori   6'hE
   `define OP_lui    6'hF
   `define OP_lw    6'h23
   `define OP_sw    6'h2B

module single_cycle_mips 
(
	input clk,
	input reset
);
 
	initial begin
		$display("Single Cycle MIPS Implemention");
		$display("Name & Student ID");
	end

	reg [31:0] PC;          // Keep PC as it is, its name is used in higher level test bench

   wire [31:0] instr;
   wire [ 5:0] op   = instr[31:26];
   wire [ 5:0] func = instr[ 5: 0];

   wire [31:0] RD1, RD2, AluResult, MemReadData;

   wire AluZero;

   // Control Signals

   wire PCSrc;

   reg SZEn, ALUSrc, RegDst, MemtoReg, RegWrite, MemWrite, branch, beq;


   reg [3:0] AluOP;

   assign PCSrc = branch & (AluZero ^ beq);
	
	// CONTROLLER COMES HERE

   always @(*) begin
      SZEn = 1'bx;
      AluOP = 4'hx;
      ALUSrc = 1'bx;
      RegDst = 1'bx;
      MemtoReg = 1'bx;
      RegWrite = 1'b0;
      MemWrite = 1'b0;
      branch = 1'b0;
      beq = 1'b0;

    case (op)
        `R_type:
        begin case (func)
            `F_add: begin SZEn = 1'bx;
                   AluOP = `ADD;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_addu:begin SZEn = 1'bx;
                   AluOP = `ADD;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_sub: begin SZEn = 1'bx;
                   AluOP = `SUB;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_subu: begin SZEn = 1'bx;
                   AluOP = `SUB;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_and: begin SZEn = 1'bx;
                   AluOP = `AND;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_or:begin SZEn = 1'bx;
                   AluOP = `OR;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_xor: begin SZEn = 1'bx;
                   AluOP = `XOR;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_nor:begin SZEn = 1'bx;
                   AluOP = `NOR;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_slt: begin SZEn = 1'bx;
                   AluOP = `SLT;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;
            end
            `F_sltu: begin SZEn = 1'bx;
                   AluOP = `SLTU;
                   ALUSrc = 1'b0;
                   RegDst = 1'b1;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0; 
            end     
            endcase
        end
        `OP_beq: begin SZEn = 1'b1;
                   AluOP = `SUB;
                   ALUSrc = 1'b0;
                   RegDst = 1'bx;
                   MemtoReg = 1'bx;
                   RegWrite = 1'b0;
                   MemWrite = 1'b0;     
                   branch =1'b1;
                   beq = 1'b0;
        end
        `OP_bnq: begin SZEn = 1'b1;
                   AluOP = `SUB;
                   ALUSrc = 1'b0;
                   RegDst = 1'bx;
                   MemtoReg = 1'bx;
                   RegWrite = 1'b0;
                   MemWrite = 1'b0;   
                   branch =1'b1;
                   beq = 1'b1; 
        end
        `OP_addi: begin SZEn = 1'b1;
                   AluOP = `ADD;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;  
        end  
        `OP_addiu: begin SZEn = 1'b1;
                   AluOP = `ADD;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;    
        end
        `OP_slti: begin SZEn = 1'b1;
                   AluOP = `SLT;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;  
        end  
      
        `OP_sltiu: begin SZEn = 1'b1;
                   AluOP = `SLTU;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;    
        end
        `OP_andi: begin SZEn = 1'b0;
                   AluOP = `AND;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;   
        end 
        `OP_ori: begin SZEn = 1'b0;
                   AluOP = `OR;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;    
        end
        `OP_xori: begin SZEn = 1'b0;
                   AluOP = `XOR;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;   
        end 
        `OP_lui: begin SZEn = 1'b0;
                   AluOP = `LUI;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b0;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;    
        end
        `OP_lw: begin SZEn = 1'b1;
                   AluOP = `ADD;
                   ALUSrc = 1'b1;
                   RegDst = 1'b0;
                   MemtoReg = 1'b1;
                   RegWrite = 1'b1;
                   MemWrite = 1'b0;    
        end
        `OP_sw: begin SZEn = 1'b1;
                   AluOP = `ADD;
                   ALUSrc = 1'b1;
                   RegDst = 1'bx;
                   MemtoReg = 1'bx;
                   RegWrite = 1'b0;
                   MemWrite = 1'b1;     
        end
    endcase



   end


	// DATA PATH STARTS HERE

   wire [31:0] PCplus4 = PC + 4'h4;

   wire [31:0] WD = MemtoReg ? MemReadData : AluResult;

   wire [ 4:0] WR = RegDst ? instr[15:11] : instr[20:16];

   wire [31:0] Imm32 = SZEn ? {{16{instr[15]}},instr[15:0]} : {16'h0, instr[15:0]};
                    // ZSEn: 1 sign extend, 0 zero extend

   wire [31:0] PCbranch = PCplus4 + (Imm32 << 2);


   always @(posedge clk)
      if(reset)
         PC <= 32'h0;
      else
         PC <= PCSrc ? PCbranch : PCplus4;

//==========================================================//
//	instantiated modules
//==========================================================//

// Register File

   reg_file rf
   (
      .write ( RegWrite ),
      .RR1   ( instr[25:21] ),
      .RR2   ( instr[20:16] ),
      .*
	);

   my_alu alu
   (
      .Op( AluOP ),
      .A ( RD1 ),
      .B ( ALUSrc ? Imm32 : RD2),
      .X ( AluResult ),
      .Z ( AluZero )
   );
   
//	Instruction Memory
	async_mem imem			// keep the exact instance name
	(
		.clk		   (1'b0),
		.write		(1'b0),		// no write for instruction memory
		.address	   ( PC ),		   // address instruction memory with pc
		.write_data	(32'bx),
		.read_data	( instr )
	);
	
// Data Memory
	async_mem dmem			// keep the exact instance name
	(
		.clk		   ( clk ),
		.write		( MemWrite ),
		.address	   ( AluResult ),
		.write_data	( RD2 ),
		.read_data	( MemReadData )
	);

endmodule


//===============================================================================

module my_alu(
   input  [3:0] Op,
   input  [31:0] A,
   input  [31:0] B,
   output [31:0] X,
   output        Z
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
         `AND : x = A & B;
         `OR  : x = A | B;
         `NOR : x = ~(A | B);
         `XOR : x = A ^ B;
         `LUI : x = {B[15:0], 16'h0};
         default : x = 32'hxxxxxxxx;
      endcase

   assign X = x;
   assign Z = x == 32'h00000000;

endmodule

//===============================================================================

