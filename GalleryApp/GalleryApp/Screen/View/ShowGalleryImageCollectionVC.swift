const express = require('express');
const app = express();
const bodyParser = require('body-parser');
const port = 3000;

// Middleware
app.use(bodyParser.json());

let otpStore = {}; // A simple in-memory store for OTPs

// Route to generate OTP
app.post('/generate-otp', (req, res) => {
    const { phoneNumber } = req.body;
    
    // Generate a random OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    
    // Store OTP associated with phone number
    otpStore[phoneNumber] = otp;
    
    // Respond with the OTP
    res.status(200).json({ message: 'OTP sent successfully', otp: otp });
});

// Route to verify OTP
app.post('/verify-otp', (req, res) => {
    const { phoneNumber, otp } = req.body;
    
    // Verify the OTP
    if (otpStore[phoneNumber] === otp) {
        delete otpStore[phoneNumber]; // Remove OTP after successful verification
        res.status(200).json({ message: 'OTP verified successfully' });
    } else {
        res.status(400).json({ message: 'Invalid OTP' });
    }
});

app.listen(port, () => {
    console.log(`Server running at http://localhost:${port}`);
});
