// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {MockERC20} from "solmate/test/utils/mocks/MockERC20.sol";
import {DSTestPlus} from "test/utils/DSTestPlus.sol";
import {IShade} from "src/interface/IShade.sol";
import {IShadeHookReceiver} from "src/interface/IShadeHookReceiver.sol";
import {IQuoter} from "src/interface/IQuoter.sol";

contract DeployShadeTest is DSTestPlus {
  address Shade = 0xFb2dc580Eed955B528407b4d36FfaFe3da685401;
  MockERC20 token;
  MockERC20 token2;
  address alice = address(0x202204);
  address bob = address(0x202205);
  bytes32 pkx = "pkx";
  bytes32 ciphertext = "ciphertext";

  function setUp() public virtual {
    deployShade();
    vm.label(Shade, "Shade");
    createMockERC20AndMint(address(this), 1e9 ether);
    vm.deal(address(this), 1e5 ether);
  }

  function deployShade() public virtual {
    // Deploy Shade at an arbitrary address, then place the resulting bytecode at the same address
    // as the production deploys.
    vm.etch(
      Shade,
      (deployCode("test/utils/Shade.json", bytes(abi.encode(0, address(this), address(this))))).code
    );
  }

  function createMockERC20AndMint(address addr, uint256 amount) public {
    token = new MockERC20("Test", "TT", 18);
    token2 = new MockERC20("Test2", "TT2", 18);
    token.mint(addr, amount);
    token2.mint(addr, amount);
  }

  function createDigestAndSign(
    address _acceptor,
    address _tokenAddr,
    address _sponsor,
    uint256 _sponsorFee,
    IShadeHookReceiver _hook,
    bytes memory _data,
    uint256 _privateKey
  ) internal returns (uint8 v, bytes32 r, bytes32 s) {
    bytes32 _digest = keccak256(
      abi.encodePacked(
        "\x19Ethereum Signed Message:\n32",
        keccak256(
          abi.encode(
            block.chainid,
            address(Shade),
            _acceptor,
            _tokenAddr,
            _sponsor,
            _sponsorFee,
            address(_hook),
            _data
          )
        )
      )
    );

    return vm.sign(_privateKey, _digest);
  }
}

