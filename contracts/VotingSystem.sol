// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title VotingSystem
 * @author Mark
 * @notice A decentralized, transparent voting system on the blockchain.
 * @dev Demonstrates: mappings, events, modifiers, constructor, structs, enums, view/pure functions.
 */
contract VotingSystem {

    // ─────────────────────────────────────────────
    //  ENUMS & STRUCTS
    // ─────────────────────────────────────────────

    enum ElectionState { Registration, Voting, Ended }

    struct Candidate {
        uint256 id;
        string name;
        string party;
        uint256 voteCount;
        bool exists;
    }

    struct Voter {
        bool isRegistered;
        bool hasVoted;
        uint256 votedCandidateId;
    }

    // ─────────────────────────────────────────────
    //  STATE VARIABLES
    // ─────────────────────────────────────────────

    address public immutable owner;
    string public electionName;
    ElectionState public state;

    uint256 private candidateCount;
    uint256 private totalVotes;

    mapping(uint256 => Candidate) private candidates;
    mapping(address => Voter) private voters;

    uint256[] private candidateIds;

    // ─────────────────────────────────────────────
    //  EVENTS
    // ─────────────────────────────────────────────

    event CandidateAdded(uint256 indexed candidateId, string name, string party);
    event VoterRegistered(address indexed voter);
    event VoteCast(address indexed voter, uint256 indexed candidateId);
    event ElectionStateChanged(ElectionState newState);
    event ElectionEnded(uint256 indexed winnerId, string winnerName, uint256 voteCount);

    // ─────────────────────────────────────────────
    //  MODIFIERS
    // ─────────────────────────────────────────────

    modifier onlyOwner() {
        require(msg.sender == owner, "VotingSystem: caller is not the owner");
        _;
    }

    modifier inState(ElectionState _state) {
        require(state == _state, "VotingSystem: invalid election state for this action");
        _;
    }

    modifier onlyRegisteredVoter() {
        require(voters[msg.sender].isRegistered, "VotingSystem: voter is not registered");
        _;
    }

    modifier hasNotVoted() {
        require(!voters[msg.sender].hasVoted, "VotingSystem: voter has already cast a vote");
        _;
    }

    // ─────────────────────────────────────────────
    //  CONSTRUCTOR
    // ─────────────────────────────────────────────

    /**
     * @param _electionName A human-readable name for this election.
     */
    constructor(string memory _electionName) {
        owner = msg.sender;
        electionName = _electionName;
        state = ElectionState.Registration;
    }

    // ─────────────────────────────────────────────
    //  OWNER FUNCTIONS
    // ─────────────────────────────────────────────

    /**
     * @notice Add a candidate during the Registration phase.
     * @param _name  Full name of the candidate.
     * @param _party Political party or affiliation.
     */
    function addCandidate(string calldata _name, string calldata _party)
        external
        onlyOwner
        inState(ElectionState.Registration)
    {
        require(bytes(_name).length > 0, "VotingSystem: candidate name cannot be empty");

        candidateCount++;
        candidates[candidateCount] = Candidate({
            id: candidateCount,
            name: _name,
            party: _party,
            voteCount: 0,
            exists: true
        });
        candidateIds.push(candidateCount);

        emit CandidateAdded(candidateCount, _name, _party);
    }

    /**
     * @notice Register a voter's address so they may cast a ballot.
     * @param _voter Address of the voter to register.
     */
    function registerVoter(address _voter)
        external
        onlyOwner
        inState(ElectionState.Registration)
    {
        require(_voter != address(0), "VotingSystem: invalid voter address");
        require(!voters[_voter].isRegistered, "VotingSystem: voter already registered");

        voters[_voter] = Voter({
            isRegistered: true,
            hasVoted: false,
            votedCandidateId: 0
        });

        emit VoterRegistered(_voter);
    }

    /**
     * @notice Move the election from Registration → Voting.
     */
    function startVoting()
        external
        onlyOwner
        inState(ElectionState.Registration)
    {
        require(candidateCount >= 2, "VotingSystem: need at least 2 candidates");
        state = ElectionState.Voting;
        emit ElectionStateChanged(state);
    }

    /**
     * @notice End the voting phase and emit the winner.
     */
    function endElection()
        external
        onlyOwner
        inState(ElectionState.Voting)
    {
        state = ElectionState.Ended;
        emit ElectionStateChanged(state);

        (uint256 winnerId, string memory winnerName, uint256 winnerVotes) = getWinner();
        emit ElectionEnded(winnerId, winnerName, winnerVotes);
    }

    // ─────────────────────────────────────────────
    //  VOTER FUNCTIONS
    // ─────────────────────────────────────────────

    /**
     * @notice Cast a vote for a candidate.
     * @param _candidateId The ID of the candidate to vote for.
     */
    function castVote(uint256 _candidateId)
        external
        inState(ElectionState.Voting)
        onlyRegisteredVoter
        hasNotVoted
    {
        require(candidates[_candidateId].exists, "VotingSystem: candidate does not exist");

        voters[msg.sender].hasVoted = true;
        voters[msg.sender].votedCandidateId = _candidateId;
        candidates[_candidateId].voteCount++;
        totalVotes++;

        emit VoteCast(msg.sender, _candidateId);
    }

    // ─────────────────────────────────────────────
    //  VIEW FUNCTIONS
    // ─────────────────────────────────────────────

    /// @notice Returns full details for a specific candidate.
    function getCandidate(uint256 _candidateId)
        external
        view
        returns (uint256 id, string memory name, string memory party, uint256 voteCount)
    {
        require(candidates[_candidateId].exists, "VotingSystem: candidate does not exist");
        Candidate storage c = candidates[_candidateId];
        return (c.id, c.name, c.party, c.voteCount);
    }

    /// @notice Returns all candidates as parallel arrays.
    function getAllCandidates()
        external
        view
        returns (uint256[] memory ids, string[] memory names, string[] memory parties, uint256[] memory voteCounts)
    {
        uint256 len = candidateIds.length;
        ids       = new uint256[](len);
        names     = new string[](len);
        parties   = new string[](len);
        voteCounts = new uint256[](len);

        for (uint256 i = 0; i < len; i++) {
            Candidate storage c = candidates[candidateIds[i]];
            ids[i]        = c.id;
            names[i]      = c.name;
            parties[i]    = c.party;
            voteCounts[i] = c.voteCount;
        }
    }

    /// @notice Returns registration and voting status for any address.
    function getVoterStatus(address _voter)
        external
        view
        returns (bool isRegistered, bool hasVoted, uint256 votedFor)
    {
        Voter storage v = voters[_voter];
        return (v.isRegistered, v.hasVoted, v.votedCandidateId);
    }

    /// @notice Returns the total number of votes cast.
    function getTotalVotes() external view returns (uint256) {
        return totalVotes;
    }

    /// @notice Returns the total number of candidates.
    function getCandidateCount() external view returns (uint256) {
        return candidateCount;
    }

    /**
     * @notice Computes and returns the current leader (or winner after election ends).
     * @dev In case of a tie, returns the candidate with the lower ID.
     */
    function getWinner()
        public
        view
        returns (uint256 winnerId, string memory winnerName, uint256 winnerVotes)
    {
        require(candidateCount > 0, "VotingSystem: no candidates registered");

        for (uint256 i = 0; i < candidateIds.length; i++) {
            Candidate storage c = candidates[candidateIds[i]];
            if (c.voteCount > winnerVotes) {
                winnerVotes = c.voteCount;
                winnerId    = c.id;
                winnerName  = c.name;
            }
        }
    }

    // ─────────────────────────────────────────────
    //  PURE UTILITY
    // ─────────────────────────────────────────────

    /**
     * @notice Returns a human-readable label for the current election state.
     * @dev Pure-style logic wrapped in a view because it reads `state`.
     */
    function getStateName() external view returns (string memory) {
        if (state == ElectionState.Registration) return "Registration";
        if (state == ElectionState.Voting)       return "Voting";
        return "Ended";
    }
}
