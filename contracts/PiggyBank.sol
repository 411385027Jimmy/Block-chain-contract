// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PiggyBankV2 {
    address public owner;
    uint256 public unlockTime;
    uint256 public lockDuration; // 固定鎖定時長

    // 部署時設定這台存錢筒每次要鎖多久（秒）
    constructor(uint256 _lockDurationSeconds) {
        owner = msg.sender;
        lockDuration = _lockDurationSeconds;
        unlockTime = 0; // 初始狀態沒錢，不需要倒數
    }

    // 核心邏輯：每次收到錢，就把解鎖時間重設為「現在 + 鎖定時長」
    receive() external payable {
        unlockTime = block.timestamp + lockDuration;
    }

    // 領錢邏輯：必須是主人且時間已到
    function withdraw() public {
        require(msg.sender == owner, "You are not the owner!");
        require(unlockTime > 0, "No funds to withdraw!");
        require(block.timestamp >= unlockTime, "It is too early to withdraw!");

        uint256 amount = address(this).balance;
        payable(owner).transfer(amount);
        
        // 領完後將解鎖時間歸零，直到下次有人存錢
        unlockTime = 0;
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}