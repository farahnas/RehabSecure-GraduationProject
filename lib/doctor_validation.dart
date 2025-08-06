import 'dart:typed_data';

import 'package:eth_sig_util/util/keccak.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';
import 'package:flutter/material.dart';
import 'package:eth_sig_util/eth_sig_util.dart';
import 'dart:convert';

class DoctorValidation {
  final String rpcUrl =
      "https://sepolia.infura.io/v3/259997fba92249bc95cc476e07511684"; // Replace with your Infura project ID
  final String contractAddress =
      "0x157c2d4d71c9d830959bbfd7c5cb52cf9ca8e2b3"; // Replace with your deployed contract address
  final String abi = '''[
    {
      "inputs": [
        { "internalType": "string[]", "name": "universityNames", "type": "string[]" },
        { "internalType": "address[]", "name": "publicKeys", "type": "address[]" }
      ],
      "name": "registerUniversities",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        { "internalType": "string", "name": "universityName", "type": "string" }
      ],
      "name": "getUniversityPublicKey",
      "outputs": [
        { "internalType": "address", "name": "", "type": "address" }
      ],
      "stateMutability": "view",
      "type": "function"
    }
  ]''';

  Future<EthereumAddress?> getUniversityPublicKey(String universityName) async {
    final client = Web3Client(rpcUrl, Client());
    final contract = DeployedContract(
      ContractAbi.fromJson(abi, "UniversityRegistry"),
      EthereumAddress.fromHex(contractAddress),
    );
    final function = contract.function("getUniversityPublicKey");
    final result = await client
        .call(contract: contract, function: function, params: [universityName]);
    await client.dispose();

    if (result.isNotEmpty) {
      // The contract now returns an address directly
      return result.first as EthereumAddress;
    } else {
      debugPrint("University public key not found.");
      return null; // Or handle the case where the key is not found
    }
  }

  Future<bool> verifyUniversitySignature({
    required String university,
    required String licenseNumber,
    required String signature,
  }) async {
    try {
      final universityAddress = await getUniversityPublicKey(university);
      if (universityAddress == null) {
        debugPrint("University public key not found.");
        return false;
      }

      // Data to hash MUST match what's signed in JavaScript
      final dataToHash = "$licenseNumber$university";
      final dataHash = keccakUtf8([dataToHash]);

      // Recover address using eth_sig_util
      final recoveredAddress = await EthSigUtil.recoverPersonalSignature(
        signature: signature,
        message: dataHash,
      );

      debugPrint("Recovered Address: $recoveredAddress");
      debugPrint("Expected Address: ${universityAddress.hex}");
      debugPrint(
          "Comparison result: ${recoveredAddress.toLowerCase() == universityAddress.hex.toLowerCase()}");

      return recoveredAddress.toLowerCase() ==
          universityAddress.hex.toLowerCase();
    } catch (e) {
      debugPrint("Error verifying university signature: $e");
      return false;
    }
  }

  Uint8List keccakUtf8(List<String> parts) {
    final input = utf8.encode(parts.join());
    return keccak256(Uint8List.fromList(input));
  }
}
