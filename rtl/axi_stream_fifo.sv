module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH)
)(
    input  logic                  clk,
    input  logic                  rst, //Active High

    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,

    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,

    output logic                  full,
    output logic                  empty
);

//////// Internal memory block
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // PoinTeRs(ptr)
    logic [ADDR_WIDTH-1:0] wr_ptr, rd_ptr; 
    logic [ADDR_WIDTH:0]   count;
////////-------------------------------------------------------------------------------------------------------------------
   
    always_ff @(posedge clk) begin
        if (rst) begin   /// for active low, rst_n replce condition with !rst
            wr_ptr <= 0;
			rd_ptr <= 0;
        end else if (wr_en && !full) begin   // Write logic
            mem[wr_ptr] <= wr_data;
            wr_ptr <= wr_ptr + 1;
        end else if (rd_en && !empty) begin // Read logic
            rd_ptr <= rd_ptr + 1;
			rd_data <= mem[rd_ptr];
        end
    end

////////-------------------------------------------------------------------------------------------------------------------
    // Count tracking_write logic-> wr_en ==1 and full==0, read logic -> rd_en and empty ==0
    always_ff @(posedge clk) begin
        if (rst) begin
            count <= 0;
        end else begin
            case ({wr_en && !full, rd_en && !empty}) ///concatenate both logics and make case expression
                2'b10: count <= count + 1; // write only
                2'b01: count <= count - 1; // read only
                default: count <= count;   // no op or simultaneous R/W
            endcase
        end
    end

    // Status flags
    assign full  = (count == DEPTH);/// always keeps "full" control signal updated
    assign empty = (count == 0); /// always keeps "empty" control signal updated

endmodule
