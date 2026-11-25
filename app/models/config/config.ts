import { InstanceProviderType } from '@procivis/react-native-one-core';

export interface WalletProviderConfiguration {
  host: string;
  type: InstanceProviderType;
  url: string;
}

/** features enabled/disabled per flavor */
export interface FeatureFlags {
  /** BLE enabled */
  bleEnabled: boolean;
  /** HTTP transport enabled */
  httpTransportEnabled: boolean;
  /** ISO mDL flows enabled */
  isoMdl: boolean;
  /** language selection enabled in settings */
  localization: boolean;
  /** MQTT transport enabled */
  mqttTransportEnabled: boolean;
  /** Grouping multiformat credentials in one card during issuance */
  multiformatCredentialIssuanceGrouping: boolean;
  /** NFC (HCE) support enabled */
  nfcEnabled: boolean;
  /** create request credential enabled */
  requestCredentialEnabled: boolean;
  /** ubiquRse enabled */
  ubiquRse: boolean;
}

export interface Configuration {
  appName: string;
  appleStoreId: string;
  customOpenIdUrlScheme?: string;
  featureFlags: FeatureFlags;
  googleStoreId: string;
  requestCredentialRedirectUri?: string;
  signDocumentRedirectUri?: string;
  walletProvider?: WalletProviderConfiguration;
}

export type LocaleOverride = Record<string /* language */, unknown>;
