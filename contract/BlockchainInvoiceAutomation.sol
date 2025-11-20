// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
 *  Project: Blockchain Invoice Automation
 *  Author: ChatGPT
 */

contract Project {
    struct Invoice {
        uint256 id;
        address issuer;
        address client;
        uint256 amount;
        bool paid;
        uint256 timestamp;
    }

    uint256 public invoiceCount;
    mapping(uint256 => Invoice) public invoices;

    event InvoiceCreated(uint256 id, address indexed issuer, address indexed client, uint256 amount);
    event InvoicePaid(uint256 id, address indexed payer, uint256 amount);

    /// @notice Create a new invoice
    function createInvoice(address _client, uint256 _amount) external {
        require(_client != address(0), "Invalid client address");
        require(_amount > 0, "Amount must be greater than zero");

        invoiceCount++;
        invoices[invoiceCount] = Invoice({
            id: invoiceCount,
            issuer: msg.sender,
            client: _client,
            amount: _amount,
            paid: false,
            timestamp: block.timestamp
        });

        emit InvoiceCreated(invoiceCount, msg.sender, _client, _amount);
    }

    /// @notice Pay an invoice
    function payInvoice(uint256 _invoiceId) external payable {
        Invoice storage inv = invoices[_invoiceId];
        require(inv.id != 0, "Invoice does not exist");
        require(msg.sender == inv.client, "Only the client can pay this invoice");
        require(!inv.paid, "Invoice already paid");
        require(msg.value == inv.amount, "Incorrect payment amount");

        inv.paid = true;
        payable(inv.issuer).transfer(msg.value);

        emit InvoicePaid(_invoiceId, msg.sender, msg.value);
    }

    /// @notice Get details of an invoice
    function getInvoice(uint256 _invoiceId)
        external
        view
        returns (
            uint256 id,
            address issuer,
            address client,
            uint256 amount,
            bool paid,
            uint256 timestamp
        )
    {
        Invoice memory inv = invoices[_invoiceId];
        return (inv.id, inv.issuer, inv.client, inv.amount, inv.paid, inv.timestamp);
    }
}
