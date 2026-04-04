// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title WeatherOracle
 * @dev Simplified weather oracle consumer for GigSafe.
 * In production, this would integrate with Chainlink oracles.
 * For dev/testnet, owner can submit weather readings directly.
 */
contract WeatherOracle {
    address public owner;
    address public payoutContract;

    struct WeatherReading {
        string pincode;
        uint256 rainfallMmHr;   // Rainfall in mm/hr (scaled by 100 for precision)
        uint256 tempCelsius;    // Temperature in Celsius (scaled by 100)
        uint256 aqi;            // Air Quality Index
        uint256 timestamp;
        bool isValid;
    }

    // Pincode => latest reading
    mapping(string => WeatherReading) public latestReadings;
    
    // Trigger thresholds (scaled by 100)
    uint256 public constant RAIN_PARTIAL_THRESHOLD = 1500;  // 15.00 mm/hr
    uint256 public constant RAIN_FULL_THRESHOLD = 3500;     // 35.00 mm/hr
    uint256 public constant HEAT_PARTIAL_THRESHOLD = 4000;  // 40.00°C
    uint256 public constant HEAT_FULL_THRESHOLD = 4400;     // 44.00°C
    uint256 public constant AQI_PARTIAL_THRESHOLD = 200;
    uint256 public constant AQI_FULL_THRESHOLD = 350;

    event WeatherUpdated(string pincode, uint256 rainfall, uint256 temp, uint256 aqi);
    event TriggerFired(string pincode, string triggerType, string severity);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor(address _payoutContract) {
        owner = msg.sender;
        payoutContract = _payoutContract;
    }

    /**
     * @dev Submit a weather reading for a pincode.
     * In production, this would be called by a Chainlink oracle callback.
     */
    function submitReading(
        string calldata pincode,
        uint256 rainfallMmHr,
        uint256 tempCelsius,
        uint256 aqi
    ) external onlyOwner {
        latestReadings[pincode] = WeatherReading({
            pincode: pincode,
            rainfallMmHr: rainfallMmHr,
            tempCelsius: tempCelsius,
            aqi: aqi,
            timestamp: block.timestamp,
            isValid: true
        });

        emit WeatherUpdated(pincode, rainfallMmHr, tempCelsius, aqi);

        // Check triggers
        _checkTriggers(pincode, rainfallMmHr, tempCelsius, aqi);
    }

    function _checkTriggers(
        string memory pincode,
        uint256 rainfall,
        uint256 temp,
        uint256 aqi
    ) internal {
        if (rainfall >= RAIN_FULL_THRESHOLD) {
            emit TriggerFired(pincode, "heavy_rain", "full");
        } else if (rainfall >= RAIN_PARTIAL_THRESHOLD) {
            emit TriggerFired(pincode, "heavy_rain", "partial");
        }

        if (temp >= HEAT_FULL_THRESHOLD) {
            emit TriggerFired(pincode, "extreme_heat", "full");
        } else if (temp >= HEAT_PARTIAL_THRESHOLD) {
            emit TriggerFired(pincode, "extreme_heat", "partial");
        }

        if (aqi >= AQI_FULL_THRESHOLD) {
            emit TriggerFired(pincode, "severe_aqi", "full");
        } else if (aqi >= AQI_PARTIAL_THRESHOLD) {
            emit TriggerFired(pincode, "severe_aqi", "partial");
        }
    }

    function getLatestReading(string calldata pincode)
        external view returns (WeatherReading memory)
    {
        return latestReadings[pincode];
    }

    function setPayoutContract(address _payoutContract) external onlyOwner {
        payoutContract = _payoutContract;
    }
}
