# Nafath WireMock Simulator

This project simulates the Nafath service using WireMock with webhook capabilities to test different authentication scenarios and callback mechanisms.

## Overview

The Nafath service simulator provides three different response scenarios based on the national ID provided in the request:
- **COMPLETED**: Successful authentication (default behavior)
- **WAITING**: Authentication pending (specific national IDs)
- **REJECTED**: Authentication rejected (specific national IDs)

## Process Flow

![Nafath Flow Chart Diagram](Nafath-flow-chart-diagram.png) <br>

## Detailed Flow Sequence

![Nafath Flow Sequence Diagram](Nafath-sequence-diagram.png) <br>

## Setup

### Prerequisites
- Java 8 or higher
- WireMock standalone JAR (included: `wiremock-standalone-3.13.1.jar`)

### Installation
```bash
# Make the run script executable
chmod +x run-wiremock.sh

# Start the WireMock server
./run-wiremock.sh
```

The server will start on port 8081 with the following configuration:
- Root directory: Current directory
- Port: 8081
- Extensions: Webhooks enabled

## Configuration

### Mappings

The simulator includes three mapping configurations with different priorities:

#### 1. Nafath Rejected Mapping (Priority: 5)
- **Trigger**: Specific national IDs: `4785469`, `22130548`, `112014563`
- **Response**: Returns `REJECTED` status after 4 seconds
- **Webhook**: Sends callback to `http://localhost:8085/api/v1/nafath/callback`

#### 2. Nafath Waiting Mapping (Priority: 7)
- **Trigger**: Specific national IDs: `4545454`, `1212121212`, `565656565`
- **Response**: Returns `WAITING` status after 4 seconds
- **Webhook**: Sends callback to `http://localhost:8085/api/v1/nafath/callback`

#### 3. Nafath Completed Mapping (Priority: 10)
- **Trigger**: Any other national ID (default behavior)
- **Response**: Returns `COMPLETED` status after 2 seconds
- **Webhook**: Sends callback to `http://localhost:8085/api/v1/nafath/callback`

### Request Format

All mappings expect POST requests to `/wireMock/elm/nafath` with:

**Headers:**
- `local`: Language code (AR or EN)
- `requestId`: Unique transaction identifier

**Body:**
```json
{
  "nationalId": "1234567890",
  "service": "REDEEM_VOUCHER"
}
```

**Common Service Values:**
- `REDEEM_VOUCHER` - For voucher redemption operations
- `OPEN_ACCOUNT` - For account opening operations
- `TRANSFER_FUNDS` - For fund transfer operations
- `UPDATE_PROFILE` - For profile update operations
- `VERIFY_IDENTITY` - For identity verification operations

### Response Format

The simulator returns a JSON response:
```json
{
  "randomNumber": "42",
  "transactionId": "your-request-id"
}
```

## Testing

### Basic Test
```bash
curl -X POST http://localhost:8081/wireMock/elm/nafath \
  -H "Content-Type: application/json" \
  -H "local: EN" \
  -H "requestId: test-123" \
  -d '{"nationalId": "1234567890", "service": "REDEEM_VOUCHER"}'
```

### Test Different Scenarios

#### Test Rejected Status
```bash
curl -X POST http://localhost:8081/wireMock/elm/nafath \
  -H "Content-Type: application/json" \
  -H "local: AR" \
  -H "requestId: test-rejected" \
  -d '{"nationalId": "4785469", "service": "OPEN_ACCOUNT"}'
```

#### Test Waiting Status
```bash
curl -X POST http://localhost:8081/wireMock/elm/nafath \
  -H "Content-Type: application/json" \
  -H "local: EN" \
  -H "requestId: test-waiting" \
  -d '{"nationalId": "4545454", "service": "TRANSFER_FUNDS"}'
```

#### Test Completed Status
```bash
curl -X POST http://localhost:8081/wireMock/elm/nafath \
  -H "Content-Type: application/json" \
  -H "local: AR" \
  -H "requestId: test-completed" \
  -d '{"nationalId": "999999999", "service": "VERIFY_IDENTITY"}'
```

## Webhook Callbacks

The simulator automatically sends webhook callbacks to `http://localhost:8085/api/v1/nafath/callback` with:

**Completed Status:**
```json
{
  "transactionId": "your-request-id",
  "status": "COMPLETED"
}
```

**Waiting Status:**
```json
{
  "transactionId": "your-request-id",
  "status": "WAITING"
}
```

**Rejected Status:**
```json
{
  "transactionId": "your-request-id",
  "status": "REJECTED"
}
```

## File Structure

```
nafath-wiremock/
├── __files/
│   └── elm/
│       └── nafath_response.json          # Response template
├── mappings/
│   ├── nafath_completed_mapping.json     # Default completed mapping
│   ├── nafath_rejected_mapping.json      # Rejected status mapping
│   └── nafath_waiting_mapping.json       # Waiting status mapping
├── run-wiremock.sh                       # Startup script
├── wiremock-standalone-3.13.1.jar       # WireMock standalone
└── README.md
```

## Customization

### Adding New National IDs
To add new national IDs for specific statuses, edit the corresponding mapping file:

1. **For Rejected Status**: Add to `nafath_rejected_mapping.json`
2. **For Waiting Status**: Add to `nafath_waiting_mapping.json`

### Modifying Response Delays
Adjust the `delay.milliseconds` value in the webhook configuration of each mapping file.

### Changing Webhook URL
Update the `url` field in the `postServeActions.webhook` section of each mapping file.

### Adding New Services
The service field is flexible and can accept any string value. Common patterns include:
- `ACTION_OBJECT` (e.g., `CREATE_USER`, `DELETE_FILE`)
- `VERB_NOUN` (e.g., `SEND_MESSAGE`, `RECEIVE_PAYMENT`)
- `OPERATION_TYPE` (e.g., `BATCH_PROCESS`, `REAL_TIME_SYNC`)

## Troubleshooting

### Common Issues

1. **Port Already in Use**: Change the port in `run-wiremock.sh` or stop other services using port 8081
2. **Java Not Found**: Ensure Java is installed and accessible from PATH
3. **Permission Denied**: Make sure `run-wiremock.sh` is executable (`chmod +x run-wiremock.sh`)

### Logs
WireMock logs will be displayed in the console when running the startup script. Monitor these logs for any errors or request information.

## API Endpoints

- **POST** `/wireMock/elm/nafath` - Main Nafath authentication endpoint
- **GET** `/__admin` - WireMock admin interface (for debugging and monitoring)
