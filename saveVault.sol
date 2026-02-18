// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
}

contract SavingsVault {
    mapping(address => uint256) private ethBalances;

    // Token balances: user => token => amount
    mapping(address => mapping(address => uint256)) private tokenBalances;


    event EtherDeposited(address indexed user, uint256 amount);
    event EtherWithdrawn(address indexed user, uint256 amount);

    event TokenDeposited(address indexed user, address indexed token, uint256 amount);
    event TokenWithdrawn(address indexed user, address indexed token, uint256 amount);


    function depositEther() external payable {
        require(msg.value > 0, "Must send Ether");

        ethBalances[msg.sender] += msg.value;

        emit EtherDeposited(msg.sender, msg.value);
    }

    // Check Ether balance
    function getEtherBalance(address user) external view returns (uint256) {
        return ethBalances[user];
    }

    // Withdraw Ether
    function withdrawEther(uint256 amount) external {
        require(ethBalances[msg.sender] >= amount, "Insufficient Ether balance");

        ethBalances[msg.sender] -= amount;

        payable(msg.sender).transfer(amount);

        emit EtherWithdrawn(msg.sender, amount);
    }

  
    function depositToken(address tokenAddress, uint256 amount) external {
        require(amount > 0, "Amount must be greater than 0");

        IERC20 token = IERC20(tokenAddress);

        // User must approve first before calling this
        require(
            token.transferFrom(msg.sender, address(this), amount),
            "Token transfer failed"
        );

        tokenBalances[msg.sender][tokenAddress] += amount;

        emit TokenDeposited(msg.sender, tokenAddress, amount);
    }

    // Check ERC20 balance
    function getTokenBalance(address user, address tokenAddress) external view returns (uint256) {
        return tokenBalances[user][tokenAddress];
    }

    // Withdraw ERC20 token
    function withdrawToken(address tokenAddress, uint256 amount) external {
        require(
            tokenBalances[msg.sender][tokenAddress] >= amount,
            "Insufficient token balance"
        );

        tokenBalances[msg.sender][tokenAddress] -= amount;

        IERC20 token = IERC20(tokenAddress);

        require(
            token.transfer(msg.sender, amount),
            "Token transfer failed"
        );

        emit TokenWithdrawn(msg.sender, tokenAddress, amount);
    }
}