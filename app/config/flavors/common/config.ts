import { InstanceProviderType } from '@procivis/react-native-one-core';
import rnuc from 'react-native-ultimate-config';

import { Configuration } from '../../../models/config/config';

export const commonConfig: Pick<
  Configuration,
  | 'featureFlags'
  | 'customOpenIdUrlScheme'
  | 'requestCredentialRedirectUri'
  | 'signDocumentRedirectUri'
  | 'walletProvider'
> = {
  customOpenIdUrlScheme: rnuc.CUSTOM_OPENID_PROOF_REQUEST_URL_SCHEME
    ? rnuc.CUSTOM_OPENID_PROOF_REQUEST_URL_SCHEME
    : undefined,
  featureFlags: {
    bleEnabled: true,
    httpTransportEnabled: true,
    isoMdl: true,
    localization: true,
    mqttTransportEnabled: true,
    multiformatCredentialIssuanceGrouping: true,
    nfcEnabled: true,
    requestCredentialEnabled: true,
    ubiquRse: true,
  },
  requestCredentialRedirectUri: `${rnuc.CONFIG_NAME}-one-wallet-${rnuc.ENVIRONMENT}-issue://request-credential-redirect`,
  signDocumentRedirectUri: `${rnuc.CONFIG_NAME}-one-wallet-${rnuc.ENVIRONMENT}-sign://sign-document-redirect`,
  walletProvider:
    rnuc.WALLET_PROVIDER_HOST &&
    rnuc.WALLET_PROVIDER_TYPE &&
    rnuc.WALLET_PROVIDER_URL
      ? {
          host: rnuc.WALLET_PROVIDER_HOST,
          type: rnuc.WALLET_PROVIDER_TYPE as InstanceProviderType,
          url: rnuc.WALLET_PROVIDER_URL,
        }
      : undefined,
};
