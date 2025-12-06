// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";

contract DSTestPlus is Test {
  using stdStorage for StdStorage;

  function setToll(address ShadeAddr, uint256 newToll) public {
    stdstore.target(address(ShadeAddr)).sig("toll()").checked_write(newToll);
  }
}

