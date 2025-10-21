 MixChain  Collaborative Music Creation Platform

MixChain is a Clarity smart contract that enables multiple artists to collaborate on music tracks with automatic ownership and royalty splitting. Built on the Stacks blockchain, it provides transparent, immutable tracking of contributions and fair distribution of royalties.

 Features

 Track Creation: Artists can create new music tracks and establish themselves as the initial creator
 Contributor Management: Add collaborators to tracks with defined ownership percentages
 Contribution Tracking: Record and track individual contributions to each track
 Royalty Distribution: Distribute royalties to all contributors based on their ownership percentages
 Track Lifecycle: Activate and deactivate tracks as needed
 Transparent Ownership: All ownership splits are recorded onchain and immutable

 Core Functions

 createtrack (title: stringascii)
Creates a new track with the caller as the creator and initial 100% owner.
 Returns: Track ID (uint)
 Example: (createtrack "My Collaboration")

 addcontributor (trackid: uint, contributor: principal, ownershippercentage: uint)
Adds a new contributor to an existing track with a specified ownership percentage.
 Requirements: Only the track creator can add contributors
 Constraints: Ownership percentage must be between 1100
 Returns: Boolean success

 recordcontribution (trackid: uint)
Records a contribution from the caller to a specific track, incrementing their contribution count.
 Requirements: Caller must be a registered contributor on the track
 Returns: Boolean success

 distributeroyalties (trackid: uint, amount: uint)
Distributes royalties to a track, updating the total royalty pool.
 Requirements: Only the track creator can distribute royalties
 Constraints: Amount must be greater than 0
 Returns: Boolean success

 gettrack (trackid: uint)
Retrieves complete track information including creator, title, creation block, total royalties, and active status.
 Returns: Track data or none if not found

 getcontributor (trackid: uint, contributor: principal)
Retrieves contributor information including ownership percentage, contribution count, and royalties earned.
 Returns: Contributor data or none if not found

 deactivatetrack (trackid: uint)
Deactivates a track, preventing further modifications.
 Requirements: Only the track creator can deactivate
 Returns: Boolean success

 Data Structures

 Track

{
  creator: principal,
  title: stringascii,
  createdat: uint (block height),
  totalroyalties: uint,
  isactive: bool
}


 Contributor

{
  ownershippercentage: uint,
  contributioncount: uint,
  royaltiesearned: uint
}


 Error Codes

 u100: Unauthorized  Caller lacks required permissions
 u101: Track not found  Track ID does not exist
 u102: Invalid split  Ownership percentage out of valid range
 u103: Contributor exists  Contributor already added to track
 u104: No royalties  Insufficient royalty balance
 u105: Invalid amount  Amount must be greater than 0

 Usage Example

clarity
 Create a new track
(createtrack "Summer Vibes")

 Add collaborators
(addcontributor u1 'SP2JXKMH007NPYAQHKJPQMAQP7QSILY2Q72CP854 u40)
(addcontributor u1 'SP3QSGJLVTQ5TR2TCDA44KYCTQCP7YVFTHEDQPGM u30)

 Record contributions
(recordcontribution u1)

 Distribute royalties
(distributeroyalties u1 u1000)


🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

 Development Setup
1. Install Clarinet
2. Clone the repository
3. Run `clarinet check` to validate contracts
4. Submit pull requests with comprehensive tests

 📄 License

This project is licensed under the MIT License  see the [LICENSE] file for details.

 🛠️ Support

 Documentation
 [Stacks Documentation](https://docs.stacks.co/)
 [Clarity Language Reference](https://docs.stacks.co/clarity/)
