// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.9;

contract Dappazon {
    address public owner;

    struct Item{
        uint256 id;
        string name;
        string category;
        string image;
        uint256 cost;
        uint256 rating;
        uint256 stock;
    }

    struct Order{
        uint256 time;
        Item item;
    }

    mapping(uint256 => Item) public items;
    mapping(address => uint256) public orderCount;
    mapping(address => mapping(uint256 => Order)) public orders;


    event List(
        string name,
        int256 cost,
        uint256 stock
    );
    event Buy(
        address buyer,
        uint256 orderId,
        uint256 itemId
    );
    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can perform this action");
        _;
    }

    function list(
        uint256 _id,
        string memory _name,
        string memory _category,
        string memory _image,
        uint256 _cost,
        uint256 _rating,
        uint256 _stock
    )public onlyOwner{
        Item memory item = Item(
            _id,
            _name,
            _category,
            _image,
            _cost,
            _rating,
            _stock
        );
        // Add the item to the blockchain (e.g., store it in a mapping)
        items[_id] = item;
        emit List(_name, int256(_cost), _stock);
    }

    function buy(uint256 _id) public payable {
        
        Item memory item = items[_id];
        Order memory order = Order(block.timestamp, item);

        require(msg.value >= item.cost, "Not enough ether to complete the purchase");
        require(item.stock > 0, "Item is out of stock");

        orderCount[msg.sender]++;
        orders[msg.sender][orderCount[msg.sender]] = order;

        item.stock = item.stock - 1;
        items[_id] = item;

        emit Buy(msg.sender, orderCount[msg.sender], item.id);
        
    }

    function withdraw() public onlyOwner {
        (bool success, ) = owner.call{value: address(this).balance}("");
        require(success, "Failed to withdraw funds");
    }
}
