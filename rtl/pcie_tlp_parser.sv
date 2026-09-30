module pcie_tlp_parser (
    input  logic [127:0] tlp_data,

    output logic [2:0]   tlp_fmt,
    output logic [4:0]   tlp_type,
    output logic [9:0]   tlp_length,

    output logic [15:0]  requester_id,
    output logic [7:0]   tag,

    output logic [3:0]   first_be,
    output logic [3:0]   last_be,

    output logic [31:0]  address,
    output logic [31:0]  data,

    output logic         is_mem_read,
    output logic         is_mem_write,
    output logic         is_cfg_read,
    output logic         is_cfg_write,

    output logic         supported_tlp
);

    // ============================================================
    // DWORD extraction
    // ============================================================

    logic [31:0] dw0;
    logic [31:0] dw1;
    logic [31:0] dw2;
    logic [31:0] dw3;

    assign dw0 = tlp_data[127:96];
    assign dw1 = tlp_data[95:64];
    assign dw2 = tlp_data[63:32];
    assign dw3 = tlp_data[31:0];


    // ============================================================
    // DW0 fields
    // ============================================================

    assign tlp_fmt    = dw0[31:29];
    assign tlp_type   = dw0[28:24];
    assign tlp_length = dw0[9:0];


    // ============================================================
    // DW1 fields
    // ============================================================

    assign requester_id = dw1[31:16];
    assign tag          = dw1[15:8];
    assign last_be      = dw1[7:4];
    assign first_be     = dw1[3:0];


    // ============================================================
    // DW2 and DW3
    // ============================================================

    assign address = dw2;
    assign data    = dw3;


    // ============================================================
    // TLP encodings used in our project
    // ============================================================

    localparam logic [2:0] FMT_3DW_NO_DATA = 3'b000;
    localparam logic [2:0] FMT_3DW_DATA    = 3'b010;

    localparam logic [4:0] TYPE_MEM  = 5'b00000;
    localparam logic [4:0] TYPE_CFG0 = 5'b00100;


    // ============================================================
    // TLP decoding
    // ============================================================

    always_comb begin

        // Default values
        is_mem_read  = 1'b0;
        is_mem_write = 1'b0;
        is_cfg_read  = 1'b0;
        is_cfg_write = 1'b0;

        supported_tlp = 1'b0;


        // --------------------------------------------------------
        // Memory Read
        // --------------------------------------------------------

        if ((tlp_fmt == FMT_3DW_NO_DATA) &&
            (tlp_type == TYPE_MEM)) begin

            is_mem_read  = 1'b1;
            supported_tlp = 1'b1;

        end


        // --------------------------------------------------------
        // Memory Write
        // --------------------------------------------------------

        else if ((tlp_fmt == FMT_3DW_DATA) &&
                 (tlp_type == TYPE_MEM)) begin

            is_mem_write = 1'b1;
            supported_tlp = 1'b1;

        end


        // --------------------------------------------------------
        // Configuration Read Type 0
        // --------------------------------------------------------

        else if ((tlp_fmt == FMT_3DW_NO_DATA) &&
                 (tlp_type == TYPE_CFG0)) begin

            is_cfg_read  = 1'b1;
            supported_tlp = 1'b1;

        end


        // --------------------------------------------------------
        // Configuration Write Type 0
        // --------------------------------------------------------

        else if ((tlp_fmt == FMT_3DW_DATA) &&
                 (tlp_type == TYPE_CFG0)) begin

            is_cfg_write = 1'b1;
            supported_tlp = 1'b1;

        end

    end

endmodule
