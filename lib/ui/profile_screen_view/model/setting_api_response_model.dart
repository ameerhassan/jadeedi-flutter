// To parse this JSON data, do
//
//     final settingApiResponseModel = settingApiResponseModelFromJson(jsonString);

import 'dart:convert';

SettingApiResponseModel settingApiResponseModelFromJson(String str) => SettingApiResponseModel.fromJson(json.decode(str));

String settingApiResponseModelToJson(SettingApiResponseModel data) => json.encode(data.toJson());

class SettingApiResponseModel {
  bool? status;
  String? message;
  Data? data;

  SettingApiResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory SettingApiResponseModel.fromJson(Map<String, dynamic> json) => SettingApiResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  Currency? currency;
  bool? enableGooglePlay;
  bool? enableStripe;
  String? stripePublicKey;
  String? stripePrivateKey;
  bool? enableRazorpay;
  String? razorpayKeyId;
  String? razorpaySecretKey;
  String? flutterwaveKeyId;
  bool? enableFlutterwave;
  String? aboutPageUrl;
  String? privacyPolicyUrl;
  String? termsAndConditionsUrl;
  String? agoraAppId;
  String? agoraAppSignKey;
  String? supportPhone;
  String? supportEmail;
  int? maxVideoDurationSec;
  PrivateKey? privateKey;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;

  Data({
    this.currency,
    this.enableGooglePlay,
    this.enableStripe,
    this.stripePublicKey,
    this.stripePrivateKey,
    this.enableRazorpay,
    this.razorpayKeyId,
    this.razorpaySecretKey,
    this.flutterwaveKeyId,
    this.enableFlutterwave,
    this.aboutPageUrl,
    this.privacyPolicyUrl,
    this.termsAndConditionsUrl,
    this.agoraAppId,
    this.agoraAppSignKey,
    this.supportPhone,
    this.supportEmail,
    this.maxVideoDurationSec,
    this.privateKey,
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        currency: json["currency"] == null ? null : Currency.fromJson(json["currency"]),
        enableGooglePlay: json["enableGooglePlay"],
        enableStripe: json["enableStripe"],
        stripePublicKey: json["stripePublicKey"],
        stripePrivateKey: json["stripePrivateKey"],
        enableRazorpay: json["enableRazorpay"],
        razorpayKeyId: json["razorpayKeyId"],
        razorpaySecretKey: json["razorpaySecretKey"],
        flutterwaveKeyId: json["flutterwaveKeyId"],
        enableFlutterwave: json["enableFlutterwave"],
        aboutPageUrl: json["aboutPageUrl"],
        privacyPolicyUrl: json["privacyPolicyUrl"],
        termsAndConditionsUrl: json["termsAndConditionsUrl"],
        agoraAppId: json["agoraAppId"],
        agoraAppSignKey: json["agoraAppSignKey"],
        supportPhone: json["supportPhone"],
        supportEmail: json["supportEmail"],
        maxVideoDurationSec: json["maxVideoDurationSec"],
        privateKey: json["privateKey"] == null ? null : PrivateKey.fromJson(json["privateKey"]),
        id: json["_id"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "currency": currency?.toJson(),
        "enableGooglePlay": enableGooglePlay,
        "enableStripe": enableStripe,
        "stripePublicKey": stripePublicKey,
        "stripePrivateKey": stripePrivateKey,
        "enableRazorpay": enableRazorpay,
        "razorpayKeyId": razorpayKeyId,
        "razorpaySecretKey": razorpaySecretKey,
        "flutterwaveKeyId": flutterwaveKeyId,
        "enableFlutterwave": enableFlutterwave,
        "aboutPageUrl": aboutPageUrl,
        "privacyPolicyUrl": privacyPolicyUrl,
        "termsAndConditionsUrl": termsAndConditionsUrl,
        "agoraAppId": agoraAppId,
        "agoraAppSignKey": agoraAppSignKey,
        "supportPhone": supportPhone,
        "supportEmail": supportEmail,
        "maxVideoDurationSec": maxVideoDurationSec,
        "privateKey": privateKey?.toJson(),
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class Currency {
  String? name;
  String? symbol;
  String? countryCode;
  String? currencyCode;
  bool? isDefault;

  Currency({
    this.name,
    this.symbol,
    this.countryCode,
    this.currencyCode,
    this.isDefault,
  });

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
        name: json["name"],
        symbol: json["symbol"],
        countryCode: json["countryCode"],
        currencyCode: json["currencyCode"],
        isDefault: json["isDefault"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "symbol": symbol,
        "countryCode": countryCode,
        "currencyCode": currencyCode,
        "isDefault": isDefault,
      };
}

class PrivateKey {
  String? type;
  String? projectId;
  String? privateKeyId;
  String? privateKey;
  String? clientEmail;
  String? clientId;
  String? authUri;
  String? tokenUri;
  String? authProviderX509CertUrl;
  String? clientX509CertUrl;
  String? universeDomain;

  PrivateKey({
    this.type,
    this.projectId,
    this.privateKeyId,
    this.privateKey,
    this.clientEmail,
    this.clientId,
    this.authUri,
    this.tokenUri,
    this.authProviderX509CertUrl,
    this.clientX509CertUrl,
    this.universeDomain,
  });

  factory PrivateKey.fromJson(Map<String, dynamic> json) => PrivateKey(
        type: json["type"],
        projectId: json["project_id"],
        privateKeyId: json["private_key_id"],
        privateKey: json["private_key"],
        clientEmail: json["client_email"],
        clientId: json["client_id"],
        authUri: json["auth_uri"],
        tokenUri: json["token_uri"],
        authProviderX509CertUrl: json["auth_provider_x509_cert_url"],
        clientX509CertUrl: json["client_x509_cert_url"],
        universeDomain: json["universe_domain"],
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "project_id": projectId,
        "private_key_id": privateKeyId,
        "private_key": privateKey,
        "client_email": clientEmail,
        "client_id": clientId,
        "auth_uri": authUri,
        "token_uri": tokenUri,
        "auth_provider_x509_cert_url": authProviderX509CertUrl,
        "client_x509_cert_url": clientX509CertUrl,
        "universe_domain": universeDomain,
      };
}
