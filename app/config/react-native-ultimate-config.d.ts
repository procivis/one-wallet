declare module 'react-native-ultimate-config' {
  type Flavor = {
    readonly CONFIG_NAME: 'procivis';
    readonly DETOX_BUILD: boolean | undefined;
    readonly ENVIRONMENT: 'dev' | 'test' | 'trial';
  };

  type Config = Flavor & {
    readonly APP_ID: string;
    readonly APP_NAME: string;
    readonly CORE_ENCRYPTION?: string;
    readonly CUSTOM_OPENID_CREDENTIAL_OFFER_URL_SCHEME: string | undefined;
    readonly CUSTOM_OPENID_PROOF_REQUEST_URL_SCHEME: string | undefined;
    readonly SENTRY_DSN?: string;
    readonly SIGN8_ACCOUNT_ID?: string;
    readonly SIGN8_CLIENT_ID?: string;
    readonly SIGN8_CLIENT_SECRET?: string;
    readonly WALLET_PROVIDER_HOST?: string;
    readonly WALLET_PROVIDER_TYPE?: string;
    readonly WALLET_PROVIDER_URL?: string;
  };
  const config: Readonly<Config>;
  export default config;
}
