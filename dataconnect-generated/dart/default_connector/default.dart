library default_connector;

import 'package:firebase_data_connect/firebase_data_connect.dart';

class DefaultConnector {
  // Field first
  final FirebaseDataConnect dataConnect;

  // Connector configuration
  static final ConnectorConfig connectorConfig = ConnectorConfig(
    'us-central1', // region
    'default',     // connector ID (must match your connector.yaml)
    'chatify',     // project ID
  );

  // Constructor
  DefaultConnector({required this.dataConnect});

  // Singleton-style accessor
  static DefaultConnector get instance {
    return DefaultConnector(
      dataConnect: FirebaseDataConnect.instanceFor(
        connectorConfig: connectorConfig,
        sdkType: CallerSDKType.generated,
      ),
    );
  }
}
