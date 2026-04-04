// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title GigSafePayout
 * @dev Core payout contract for parametric insurance claims.
 * Handles payout triggering (by oracle/admin) and claiming (by workers).
 */
contract GigSafePayout {
    address public owner;
    address public oracle;

    mapping(address => uint256) public pendingPayouts;
    mapping(string => bool) public processedEvents;

    event PayoutTriggered(address indexed worker, uint256 amount, string eventId);
    event PayoutExecuted(address indexed worker, uint256 amount);
    event OracleUpdated(address indexed oldOracle, address indexed newOracle);
    event FundsDeposited(address indexed sender, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    modifier onlyOracle() {
        require(msg.sender == oracle || msg.sender == owner, "Only oracle/owner can call this");
        _;
    }

    constructor(address _oracle) {
        owner = msg.sender;
        oracle = _oracle;
    }

    /**
     * @dev Trigger a payout for a worker. Called by oracle when weather threshold is crossed.
     * @param worker Address of the worker to receive payout
     * @param amount Payout amount in wei
     * @param eventId Unique identifier for the disruption event (prevents double-processing)
     */
    function triggerPayout(
        address worker,
        uint256 amount,
        string calldata eventId
    ) external onlyOracle {
        require(worker != address(0), "Invalid worker address");
        require(amount > 0, "Amount must be positive");
        require(!processedEvents[eventId], "Event already processed");

        processedEvents[eventId] = true;
        pendingPayouts[worker] += amount;

        emit PayoutTriggered(worker, amount, eventId);
    }

    /**
     * @dev Workers claim their pending payout.
     */
    function claimPayout() external {
        uint256 amount = pendingPayouts[msg.sender];
        require(amount > 0, "No pending payout");
        require(address(this).balance >= amount, "Insufficient contract balance");

        pendingPayouts[msg.sender] = 0;
        payable(msg.sender).transfer(amount);

        emit PayoutExecuted(msg.sender, amount);
    }

    /**
     * @dev Update the oracle address.
     */
    function setOracle(address _oracle) external onlyOwner {
        address old = oracle;
        oracle = _oracle;
        emit OracleUpdated(old, _oracle);
    }

    /**
     * @dev Deposit funds into the contract (insurance reserve).
     */
    function deposit() external payable {
        require(msg.value > 0, "Must send funds");
        emit FundsDeposited(msg.sender, msg.value);
    }

    /**
     * @dev View contract balance (insurance reserve).
     */
    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @dev Emergency withdrawal by owner.
     */
    function emergencyWithdraw() external onlyOwner {
        payable(owner).transfer(address(this).balance);
    }

    receive() external payable {
        emit FundsDeposited(msg.sender, msg.value);
    }
}
