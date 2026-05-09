const express = require('express');
const cors = require('cors');
const anchor = require('@coral-xyz/anchor');
const { Connection, PublicKey } = require('@solana/web3.js');
const bs58 = require('bs58');

const app = express();
app.use(cors());
app.use(express.json());

// ---------- CONFIGURATION ----------
const PROGRAM_ID = new PublicKey('FC45RNYc54ZUBDk5SZNSic7FCno5QdddSHsN7F7Bberb');
const connection = new Connection('https://api.devnet.solana.com', 'confirmed');
const base58PrivateKey = 'aXsCkkoAuH55XpdopWBhwQ4XjhzrAJCW6s2gQ3bnEzEATr3H4j633rRaHSnpefppGPsqLKXPLpNUtfvTFSXAsiS'; // <-- paste your key here
const organizerKeypair = anchor.web3.Keypair.fromSecretKey(bs58.decode(base58PrivateKey));

// Load IDL (make sure avoeline_solana.json is in the same folder)
const idl = require('./avoeline_solana.json');
const provider = new anchor.AnchorProvider(connection, organizerKeypair, {});
const program = new anchor.Program(idl, PROGRAM_ID, provider);

function getCertificatePda(eventId, attendeePubkey) {
  return PublicKey.findProgramAddressSync(
    [Buffer.from('certificate'), Buffer.from(eventId), attendeePubkey.toBuffer()],
    PROGRAM_ID
  )[0];
}

// Mint endpoint
app.post('/mint', async (req, res) => {
  try {
    const { eventId, eventName, attendeeName, attendeePublicKey, metadataUri } = req.body;
    const attendeePubkey = new PublicKey(attendeePublicKey);
    const certificatePda = getCertificatePda(eventId, attendeePubkey);

    const tx = await program.methods
      .mintCertificate(eventName, attendeeName, eventId, metadataUri || '')
      .accounts({
        organizer: organizerKeypair.publicKey,
        attendee: attendeePubkey,
        certificate: certificatePda,
        systemProgram: anchor.web3.SystemProgram.programId,
      })
      .transaction();

    const signature = await anchor.web3.sendAndConfirmTransaction(connection, tx, [organizerKeypair]);
    res.json({ success: true, signature, certificatePda: certificatePda.toString() });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// Verify endpoint
app.get('/verify', async (req, res) => {
  try {
    const { eventId, attendeePublicKey } = req.query;
    const attendeePubkey = new PublicKey(attendeePublicKey);
    const pda = getCertificatePda(eventId, attendeePubkey);
    const account = await program.account.certificate.fetchNullable(pda);
    if (!account) return res.json({ verified: false });
    res.json({
      verified: true,
      eventName: account.eventName,
      attendeeName: account.attendeeName,
      issuedAt: account.issuedAt.toNumber(),
      isRevoked: account.isRevoked,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

const PORT = 3000;
app.listen(PORT, () => console.log(`Backend running on port ${PORT}`));