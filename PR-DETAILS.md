Carbon Footprint Tracking Feature

## Overview
Adds comprehensive carbon footprint tracking capabilities to the waste recycling credits system, enabling users to monitor their environmental impact and track CO₂ savings from recycling activities. This independent feature enhances sustainability awareness and provides valuable metrics for environmental reporting.

## Technical Implementation
**New Data Structures:**
- `carbon-footprint-rates` map: Links waste types to CO₂ savings per kg
- `user-carbon-savings` map: Tracks individual user carbon data
- `total-carbon-saved` variable: Global carbon savings counter

**Key Functions Added:**
- `set-carbon-rate()`: Configure CO₂ savings rates for waste types
- `record-carbon-savings()`: Track individual recycling carbon impact
- `get-carbon-impact-report()`: Generate detailed carbon savings reports
- `calculate-carbon-savings()`: Calculate potential CO₂ savings
- Read-only functions for data access and reporting

**Error Handling:**
- `ERR_INVALID_CARBON_RATE` (u1010)
- `ERR_CARBON_DATA_NOT_FOUND` (u1011)

## Testing & Validation
✅ Contract passes clarinet check
✅ All npm tests successful  
✅ CI/CD pipeline configured
✅ Clarity v3 compliant with proper error handling
✅ Independent feature with no external dependencies
✅ Comprehensive data validation and access controls