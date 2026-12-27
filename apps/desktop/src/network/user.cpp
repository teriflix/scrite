/****************************************************************************
**
** Copyright (C) 2020 Prashanth N Udupa
** Author: Prashanth N Udupa (prashanth@scrite.io,
**                            prashanth.udupa@gmail.com,
**                            prashanth@vcreatelogic.com)
**
** This code is distributed under GPL v3. Complete text of the license
** can be found here: https://www.gnu.org/licenses/gpl-3.0.txt
**
** This file is provided AS IS with NO WARRANTY OF ANY KIND, INCLUDING THE
** WARRANTY OF DESIGN, MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE.
**
****************************************************************************/

#include "user.h"
#include "utils.h"
#include "scrite.h"
#include "application.h"
#include "restapicall.h"
#include "localstorage.h"
#include "peerapplookup.h"
#include "restapikey/restapikey.h"

#include <QImage>
#include <QPainter>
#include <QDateTime>
#include <QJsonArray>
#include <QJsonObject>
#include <QJsonDocument>
#include <QMetaClassInfo>
#include <QTextBoundaryFinder>

inline QStringList JsonArrayToStringList(const QJsonArray &array)
{
    QStringList ret;
    for (const QJsonValue &item : array)
        ret << item.toString();
    return ret;
}

inline bool DeepCopyGadget(const QMetaObject *mo, const void *from, void *to)
{
    bool success = true;
    for (int i = 0; i < mo->propertyCount(); i++) {
        const QMetaProperty prop = mo->property(i);
        const QVariant propValue = prop.readOnGadget(from);
        success &= prop.writeOnGadget(to, propValue);
    }
    return success;
}

inline bool DeepCompareGadget(const QMetaObject *mo, const void *a, const void *b)
{
    for (int i = 0; i < mo->propertyCount(); ++i) {
        const QMetaProperty prop = mo->property(i);
        const QVariant aValue = prop.readOnGadget(a);
        const QVariant bValue = prop.readOnGadget(b);
        const QPartialOrdering ord = QVariant::compare(aValue, bValue);
        if (ord == QPartialOrdering::Less || ord == QPartialOrdering::Greater)
            return false;
        if (ord == QPartialOrdering::Unordered && aValue != bValue)
            return false;
    }

    return true;
}

///////////////////////////////////////////////////////////////////////////////

UserInstallationInfo::UserInstallationInfo(const QJsonObject &object)
{
    this->id = object.value("_id").toString();
    this->clientId = object.value("clientId").toString();
    this->deviceId = object.value("deviceId").toString();
    this->platform = object.value("platform").toString();
    this->platformVersion = object.value("platformVersion").toString();
    this->platformType = object.value("platformType").toString();
    this->appVersion = object.value("appVersion").toString();
    this->appVariation = object.value("appVariation").toString();
    this->hostName = object.value("hostName").toString();
    this->pastAppVersions = JsonArrayToStringList(object.value("appVersions").toArray());
    this->creationDate =
            QDateTime::fromString(object.value("creationDate").toString(), Qt::ISODateWithMs);
    this->lastActivationDate =
            QDateTime::fromString(object.value("lastActivationDate").toString(), Qt::ISODateWithMs);
    this->lastSessionDate =
            QDateTime::fromString(object.value("lastSessionDate").toString(), Qt::ISODateWithMs);
    this->activated = object.value("activated").toBool();
}

UserInstallationInfo::UserInstallationInfo(const UserInstallationInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserInstallationInfo::operator==(const UserInstallationInfo &other) const
{
    return DeepCompareGadget(&staticMetaObject, static_cast<const void *>(&other),
                             static_cast<const void *>(this));
}

UserInstallationInfo &UserInstallationInfo::operator=(const UserInstallationInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

bool UserInstallationInfo::isCurrent() const
{
    return this->clientId == Application::instance()->installationId()
            && this->deviceId == Application::instance()->deviceId();
}

///////////////////////////////////////////////////////////////////////////////

UserSubscriptionPlanPricing::UserSubscriptionPlanPricing(const QJsonObject &object)
{
    this->currency = object.value("currency").toString();
    this->price = object.value("price").toDouble();
    this->actual = object.value("actual").toDouble();
    this->html = object.value("html").toString();
}

UserSubscriptionPlanPricing::UserSubscriptionPlanPricing(const UserSubscriptionPlanPricing &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserSubscriptionPlanPricing::operator==(const UserSubscriptionPlanPricing &other) const
{
    return DeepCompareGadget(&staticMetaObject, static_cast<const void *>(&other),
                             static_cast<const void *>(this));
}

UserSubscriptionPlanPricing &
UserSubscriptionPlanPricing::operator=(const UserSubscriptionPlanPricing &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

///////////////////////////////////////////////////////////////////////////////

UserSubscriptionPlanAction::UserSubscriptionPlanAction(const QJsonObject &object)
{
    this->kind = object.value("kind").toString();
    this->api = object.value("api").toString();
    this->url = object.value("url").toString();
}

UserSubscriptionPlanAction::UserSubscriptionPlanAction(const UserSubscriptionPlanAction &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserSubscriptionPlanAction::operator==(const UserSubscriptionPlanAction &other) const
{
    return DeepCompareGadget(&staticMetaObject, static_cast<const void *>(&other),
                             static_cast<const void *>(this));
}

UserSubscriptionPlanAction &
UserSubscriptionPlanAction::operator=(const UserSubscriptionPlanAction &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

///////////////////////////////////////////////////////////////////////////////

UserSubscriptionPlanInfo::UserSubscriptionPlanInfo(const QJsonObject &object)
{
    this->name = object.value("name").toString();
    this->kind = object.value("kind").toString();
    this->title = object.value("title").toString();
    this->subtitle = object.value("subtitle").toString();
    this->duration = object.value("duration").toInt();
    this->exclusive = object.value("exclusive").toBool(false);

    const QJsonObject pricing = object.value("pricing").toObject();
    this->currency = pricing.value("currency").toString();
    this->price = pricing.value("price").toDouble();
    this->pricing = UserSubscriptionPlanPricing(pricing);

    this->features = JsonArrayToStringList(object.value("features").toArray());
    this->featureNote = object.value("featureNote").toString();

    this->devices = object.value("devices").toInt();

    this->action = UserSubscriptionPlanAction(object.value("action").toObject());
}

UserSubscriptionPlanInfo::UserSubscriptionPlanInfo(const UserSubscriptionPlanInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserSubscriptionPlanInfo::operator==(const UserSubscriptionPlanInfo &other) const
{
    return DeepCompareGadget(&staticMetaObject, static_cast<const void *>(&other),
                             static_cast<const void *>(this));
}

UserSubscriptionPlanInfo &UserSubscriptionPlanInfo::operator=(const UserSubscriptionPlanInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

///////////////////////////////////////////////////////////////////////////////

UserSubscriptionInfo::UserSubscriptionInfo(const QJsonObject &object)
{
    this->id = object.value("_id").toString();
    this->kind = object.value("kind").toString();
    this->plan = UserSubscriptionPlanInfo(object.value("plan").toObject());
    this->from = QDateTime::fromString(object.value("from").toString(), Qt::ISODateWithMs);
    this->until = QDateTime::fromString(object.value("until").toString(), Qt::ISODateWithMs);
    this->orderId = object.value("wc_order_id").toString();
    this->detailsUrl = QUrl(object.value("detailsUrl").toString());
    this->isActive = object.value("isActive").toBool();
    this->isUpcoming = object.value("isUpcoming").toBool();
    this->hasExpired = object.value("hasExpired").toBool();
}

UserSubscriptionInfo::UserSubscriptionInfo(const UserSubscriptionInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserSubscriptionInfo::operator==(const UserSubscriptionInfo &other) const
{
    return DeepCompareGadget(&staticMetaObject, static_cast<const void *>(&other),
                             static_cast<const void *>(this));
}

UserSubscriptionInfo &UserSubscriptionInfo::operator=(const UserSubscriptionInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

QString UserSubscriptionInfo::description() const
{
    auto describeDays = [](int nrDays) -> QString {
        if (nrDays == 0)
            return "today";
        else if (nrDays == 1)
            return "tomorrow";
        return "in " + QString::number(nrDays) + " days";
    };

    QString ret = this->plan.title;
    if (this->isActive) {
        const int nrDays = this->daysToUntil();
        if (nrDays <= 30)
            ret += " (Expires " + describeDays(nrDays) + ")";
    } else if (this->isUpcoming) {
        const int nrDays = this->daysToFrom();
        if (nrDays <= 30)
            ret += " (Starts " + describeDays(nrDays) + ")";
        else
            ret += " (Upcoming)";
    } else if (this->hasExpired) {
        ret += " (Expired)";
    }

    return ret;
}

bool UserSubscriptionInfo::isFeatureEnabled(int feature) const
{
    return Scrite::isFeatureEnabled(Scrite::AppFeature(feature), this->plan.features);
}

bool UserSubscriptionInfo::isFeatureNameEnabled(const QString &featureName) const
{
    return Scrite::isFeatureNameEnabled(featureName, this->plan.features);
}

///////////////////////////////////////////////////////////////////////////////

UserInfo::UserInfo(const QJsonObject &object)
{
    this->id = object.value("_id").toString();
    this->email = object.value("email").toString();
    this->signUpDate =
            QDateTime::fromString(object.value("signUpDate").toString(), Qt::ISODateWithMs);
    this->timestamp =
            QDateTime::fromString(object.value("timestamp").toString(), Qt::ISODateWithMs);
    this->firstName = object.value("firstName").toString();
    this->lastName = object.value("lastName").toString();
    this->fullName = object.value("fullName").toString();
    this->experience = object.value("experience").toString();
    this->phone = object.value("phone").toString();
    this->city = object.value("city").toString();
    this->country = object.value("country").toString();
    this->wdyhas = object.value("wdyhas").toString();
    this->allowedVersionTypes = [object]() -> QStringList {
        const QJsonArray array = object.value("tags").toArray();
        const QString prefix("$va:");
        QStringList ret;
        for (const QJsonValue &item : array) {
            QString tag = item.toString();
            if (tag.startsWith(prefix)) {
                tag = tag.mid(prefix.size());
                ret.append(tag);
            }
        }
        return ret;
    }();
    this->consentToActivityLog = object.value("consentToActivityLog").toBool();
    this->consentToEmail = object.value("consentToEmail").toBool();
    this->consentToCalls = object.value("consentToCalls").toBool();
    this->consentToWhatsApp = object.value("consentToWhatsApp").toBool();

    const QJsonArray _installations = object.value("installations").toArray();
    for (const QJsonValue &_installation : _installations) {
        UserInstallationInfo info(_installation.toObject());
        this->installations << info;
    }

    const QJsonArray _subscriptions = object.value("subscriptions").toArray();
    for (const QJsonValue &_subscription : _subscriptions) {
        UserSubscriptionInfo info(_subscription.toObject());
        this->subscriptions << info;
    }

    const QJsonValue pbs = object.value("publicBetaSubscription");
    if (pbs.isObject())
        this->publicBetaSubscription = UserSubscriptionInfo(pbs.toObject());

    this->activeInstallationCount = object.value("activeInstallationCount").toInt();
    this->hasActiveSubscription = object.value("hasActiveSubscription").toBool();
    this->hasUpcomingSubscription = object.value("hasUpcomingSubscription").toBool();
    this->hasTrialSubscription = object.value("hasTrialSubscription").toBool();
    this->paidSubscriptionCount = object.value("paidSubscriptionCount").toInt();
    this->subscribedUntil =
            QDateTime::fromString(object.value("subscribedUntil").toString(), Qt::ISODateWithMs);
    this->isEarlyAdopter = object.value("isEarlyAdopter").toBool();

    this->availableFeatures = JsonArrayToStringList(object.value("availableFeatures").toArray());

    this->badgeImageUrl = QUrl(object.value("badge").toString());

    const QString btc = object.value("badgeTextColor").toString();
    this->badgeTextColor = btc.isEmpty() ? QColor(Qt::white) : QColor(btc);
}

UserInfo::UserInfo(const UserInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserInfo::operator==(const UserInfo &other) const
{
    return DeepCompareGadget(&staticMetaObject, static_cast<const void *>(&other),
                             static_cast<const void *>(this));
}

UserInfo &UserInfo::operator=(const UserInfo &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

int UserInfo::daysToSubscribedUntil() const
{
    return QDate::currentDate().daysTo(this->subscribedUntil.date()) + 1;
}

bool UserInfo::isFeatureEnabled(int feature) const
{
    return Scrite::isFeatureEnabled(Scrite::AppFeature(feature), this->availableFeatures);
}

bool UserInfo::isFeatureNameEnabled(const QString &featureName) const
{
    return Scrite::isFeatureNameEnabled(featureName, this->availableFeatures);
}

QString UserInfo::initials() const
{
    if (this->firstName.isEmpty() && this->lastName.isEmpty())
        return "S";

    const QString name = !this->firstName.isEmpty() ? this->firstName : this->lastName;

    // We need to pick the first Grapheme, and not just the first character
    // This is because non-Latin names could take more than one character to
    // construct a full Grapheme.
    QTextBoundaryFinder finder(QTextBoundaryFinder::Grapheme, name);
    finder.toStart();

    const int start = finder.position();
    if (finder.toNextBoundary() != -1) {
        const int end = finder.position();
        return name.mid(start, end - start);
    }

    return QString(name.at(0).toUpper());
}

UserMessageButton::UserMessageButton(const QJsonObject &object)
{
    this->type = QMap<QString, Type>({ { "link", LinkType } })
                         .value(object.value("type").toString(), OtherType);
    this->text = object.value("text").toString();
    this->action = QMap<QString, Action>({ { "url", UrlAction }, { "command", CommandAction } })
                           .value(object.value("action").toString(), OtherAction);
    this->endpoint = object.value("endpoint").toString();
    this->params = object.value("params");
}

UserMessageButton::UserMessageButton(const UserMessageButton &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserMessageButton::operator==(const UserMessageButton &other) const
{
    return DeepCompareGadget(&staticMetaObject, static_cast<const void *>(&other),
                             static_cast<const void *>(this));
}

UserMessageButton &UserMessageButton::operator=(const UserMessageButton &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

QDataStream &operator<<(QDataStream &ds, const UserMessageButton &umb)
{
    ds << umb.type << umb.text << umb.action << umb.endpoint << umb.params;
    return ds;
}

QDataStream &operator>>(QDataStream &ds, UserMessageButton &umb)
{
    ds >> umb.type >> umb.text >> umb.action >> umb.endpoint >> umb.params;
    return ds;
}

UserMessage::UserMessage(const QJsonObject &object)
{
    this->id = object.value("_id").toString();
    this->type = QMap<QString, Type>({ { "important", ImportantType } })
                         .value(object.value("type").toString(), DefaultType);
    this->timestamp = QDateTime::fromString(object.value("ts").toString(), Qt::ISODateWithMs);
    this->expiresOn = QDateTime::fromString(object.value("expiry").toString(), Qt::ISODateWithMs);
    this->from = object.value("from").toString();
    this->subject = object.value("subject").toString();
    this->body = object.value("body").toString();
    this->image = QUrl(object.value("image").toString());

    const QJsonArray buttons = object.value("buttons").toArray();
    for (const QJsonValue &button : buttons)
        this->buttons.append(UserMessageButton(button.toObject()));
}

UserMessage::UserMessage(const UserMessage &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
}

bool UserMessage::operator==(const UserMessage &other) const
{
    return this->id == other.id;
}

UserMessage &UserMessage::operator=(const UserMessage &other)
{
    DeepCopyGadget(&staticMetaObject, static_cast<const void *>(&other), static_cast<void *>(this));
    return *this;
}

QDataStream &operator<<(QDataStream &ds, const UserMessage &um)
{
    ds << um.id << um.timestamp << um.expiresOn << um.from << um.subject << um.body << um.image
       << um.read << um.type;
    ds << qint8(um.buttons.size());
    for (const UserMessageButton &button : um.buttons)
        ds << button;

    return ds;
}

QDataStream &operator>>(QDataStream &ds, UserMessage &um)
{
    ds >> um.id >> um.timestamp >> um.expiresOn >> um.from >> um.subject >> um.body >> um.image
            >> um.read >> um.type;

    qint8 nrButtons = 0;
    ds >> nrButtons;

    for (qint8 i = 0; i < nrButtons; i++) {
        UserMessageButton umb;
        ds >> umb;
        um.buttons.append(umb);
    }

    return ds;
}

///////////////////////////////////////////////////////////////////////////////

UserInstallationInfo User::asInstallationInfo(const QJsonObject &object)
{
    return UserInstallationInfo(object);
}

QList<UserInstallationInfo> User::asInstallationInfoList(const QJsonArray &array)
{
    QList<UserInstallationInfo> ret;
    ret.reserve(array.size());
    for (const QJsonValue &value : array)
        ret.append(UserInstallationInfo(value.toObject()));
    return ret;
}

UserSubscriptionPlanInfo User::asSubscriptionPlanInfo(const QJsonObject &object)
{
    return UserSubscriptionPlanInfo(object);
}

QList<UserSubscriptionPlanInfo> User::asSubscriptionPlanInfoList(const QJsonArray &array)
{
    QList<UserSubscriptionPlanInfo> ret;
    ret.reserve(array.size());
    for (const QJsonValue &value : array)
        ret.append(UserSubscriptionPlanInfo(value.toObject()));
    return ret;
}

UserSubscriptionInfo User::asSubscriptionInfo(const QJsonObject &object)
{
    return UserSubscriptionInfo(object);
}

QList<UserSubscriptionInfo> User::asSubscriptionInfoList(const QJsonArray &array)
{
    QList<UserSubscriptionInfo> ret;
    ret.reserve(array.size());
    for (const QJsonValue &value : array)
        ret.append(UserSubscriptionInfo(value.toObject()));
    return ret;
}

UserInfo User::asInfo(const QJsonObject &object)
{
    return UserInfo(object);
}

UserMessageButton User::asMessageButton(const QJsonObject &object)
{
    return UserMessageButton(object);
}

QList<UserMessageButton> User::asMessageButtonList(const QJsonArray &array)
{
    QList<UserMessageButton> ret;
    ret.reserve(array.size());
    for (const QJsonValue &value : array)
        ret.append(UserMessageButton(value.toObject()));
    return ret;
}

UserMessage User::asMessage(const QJsonObject &object)
{
    return UserMessage(object);
}

QList<UserMessage> User::asMessageList(const QJsonArray &array)
{
    QList<UserMessage> ret;
    ret.reserve(array.size());
    for (const QJsonValue &value : array)
        ret.append(UserMessage(value.toObject()));
    return ret;
}

///////////////////////////////////////////////////////////////////////////////

User *User::instance()
{
#ifndef SCRITE_FOSS_BUILD
    static bool firstTime = true;

    bool refreshSessionToken = firstTime;

    if (firstTime) {
        PeerAppLookup::instance();

        const QStringList appArgs = qApp->arguments();
        const QString starg = QStringLiteral("--sessionToken");
        const int stargPos = appArgs.indexOf(starg);
        if (stargPos >= 0 && appArgs.size() >= stargPos + 2) {
            const QString stok = appArgs.at(stargPos + 1);
            LocalStorage::store(LocalStorage::sessionToken, stok);
            refreshSessionToken = false;
        }
    }
#endif

    static User *theUser = new User(qApp);

#ifndef SCRITE_FOSS_BUILD
    if (firstTime) {
        if (refreshSessionToken && LocalStorage::load(LocalStorage::loginToken).isValid()) {
            SessionNewRestApiCall *api = new SessionNewRestApiCall(theUser);
            if (!api->queue(RestApi::instance()->sessionApiQueue())) {
                api->deleteLater();
            }
        } else if (LocalStorage::load(LocalStorage::sessionToken).isValid()) {
            QTimer::singleShot(0, theUser, &User::loadInfoUsingRestApiCall);
        }

        theUser->loadInfoFromStorage();
    }

    firstTime = false;
#endif

    return theUser;
}

User::User(QObject *parent) : QObject(parent)
{
    connect(this, &User::infoChanged, this, &User::loggedInChanged);
    connect(this, &User::loggedInChanged, this, &User::loadStoredMessages);
    connect(this, &User::messagesChanged, this, &User::storeMessages);

#ifdef SCRITE_FOSS_BUILD
    m_info.id = QUuid::createUuid().toString();
    m_info.email = "opensourceuser@scrite.io";
    m_info.signUpDate = QDateTime::fromString(Application::instance()->buildTimestamp());
    m_info.timestamp = QDateTime::currentDateTime();
    m_info.firstName = QStringLiteral("FOSS");
    m_info.lastName = QStringLiteral("User");
    m_info.firstName = m_info.firstName + QStringLiteral(" ") + m_info.lastName;
    m_info.allowedVersionTypes = QStringList() << Application::instance()->versionAsString();
    m_info.activeInstallationCount = 1;
    m_info.hasActiveSubscription = true;
    m_info.hasTrialSubscription = true;
    m_info.paidSubscriptionCount = 0;
    m_info.subscribedUntil = QDateTime::currentDateTime().addDays(28);
    m_info.availableFeatures = QStringList({ "*" });

    UserSubscriptionInfo info;
    info.id = QUuid::createUuid().toString();
    info.kind = QStringLiteral("trial");
    info.from = m_info.signUpDate;
    info.until = m_info.subscribedUntil;
    info.isActive = true;
    info.plan.name = QStringLiteral("foss");
    info.plan.title = QStringLiteral("FOSS Plan");
    info.plan.subtitle = QStringLiteral("Based on a FOSS Build from source code.");
    info.plan.duration = m_info.signUpDate.daysTo(m_info.subscribedUntil);
    info.plan.features = m_info.availableFeatures;
    info.plan.featureNote = QStringLiteral("All features available in the source code.");
    m_info.subscriptions.append(info);

    UserInstallationInfo device;
    device.id = QUuid::createUuid().toString();
    device.clientId = Application::instance()->installationId();
    device.deviceId = Application::instance()->deviceId();
    device.platform = Utils::Platform::typeString();
    device.platformVersion = Utils::Platform::osVersionString();
    device.platformType = Utils::Platform::architectureString();
    device.hostName = Utils::Platform::hostName();
    device.appVersion = Application::instance()->versionAsString();
    device.creationDate = m_info.signUpDate;
    device.lastActivationDate = m_info.signUpDate;
    device.lastSessionDate = m_info.signUpDate;
    device.activated = true;
    m_info.installations.append(device);
#endif
}

User::~User() { }

bool User::isLoggedIn() const
{
    return m_info.isValid();
}

bool User::canUseAppVersionType() const
{
    return Application::versionType.isEmpty() || !m_info.isValid()
            || m_info.allowedVersionTypes.contains(Application::versionType, Qt::CaseInsensitive);
}

void User::logActivity2(const QString &activity, const QJsonValue &data)
{
#ifndef SCRITE_FOSS_BUILD
    if (m_info.isValid() && !this->isBusy() && m_info.consentToActivityLog) {
        UserActivityRestApiCall *call = new UserActivityRestApiCall(qApp);
        call->setActivity("desktop/" + activity);
        call->setActivityData(data);
        call->call();
    }
#endif
}

bool User::isBusy() const
{
    RestApiCall *apiCall = this->findChild<RestApiCall *>(QString(), Qt::FindDirectChildrenOnly);
    return apiCall != nullptr;
}

int User::unreadMessageCount() const
{
#ifndef SCRITE_FOSS_BUILD
    return std::count_if(m_messages.begin(), m_messages.end(),
                         [](const UserMessage &item) { return item.read == false; });
#else
    return 0;
#endif
}

void User::checkForMessages()
{
#ifndef SCRITE_FOSS_BUILD
    if (!m_checkForMessagesTimer) {
        m_checkForMessagesTimer = new QTimer(this);
        m_checkForMessagesTimer->setInterval(30000);
        connect(m_checkForMessagesTimer, &QTimer::timeout, this, &User::checkForMessagesNow);
        this->checkForMessagesNow();
        m_checkForMessagesTimer->start();
    } else if (!m_checkForMessagesTimer->isActive()) {
        m_checkForMessagesTimer->start();
    }
#endif
}

void User::markMessagesAsRead()
{
#ifndef SCRITE_FOSS_BUILD
    int nrMessages = 0;
    for (UserMessage &message : m_messages) {
        if (!message.read) {
            message.read = true;
            ++nrMessages;
        }
    }

    if (nrMessages > 0)
        emit messagesChanged();
#endif
}

QString User::promotionText() const
{
    return m_promotionData.value("text").toString();
}

UserMessageButton User::promotionButton() const
{
    return UserMessageButton(m_promotionData.value("button").toObject());
}

void User::setInfo(const UserInfo &val)
{
#ifndef SCRITE_FOSS_BUILD
    if (m_info == val)
        return;

    m_info = val;
    emit infoChanged();

    QTimer::singleShot(100, this, &User::checkIfSubscriptionIsAboutToExpire);
    QTimer::singleShot(100, this, &User::checkIfInstallationInfoNeedsUpdate);
#endif
}

void User::setMessages(const QList<UserMessage> &val)
{
#ifndef SCRITE_FOSS_BUILD
    if (m_messages == val)
        return;

    m_messages = val;
    emit messagesChanged();
#endif
}

void User::checkIfSubscriptionIsAboutToExpire()
{
#ifndef SCRITE_FOSS_BUILD
    if (!m_info.isValid() || !m_info.hasActiveSubscription)
        return;

    const bool alreadyCheckedOnceToday = []() {
        const QString lsKey = QStringLiteral("lastSubscriptionReminderDate");
        const QVariant lastReminderDateVal = LocalStorage::load(lsKey);
        if (lastReminderDateVal.isValid()) {
            const QDate dt = lastReminderDateVal.value<QDate>();
            if (dt == QDate::currentDate())
                return true;
        }

        LocalStorage::store(lsKey, QDate::currentDate());
        return false;
    }();
    if (alreadyCheckedOnceToday)
        return;

    UserMeRestApiCall *apiCall =
            this->findChild<UserMeRestApiCall *>(QString(), Qt::FindDirectChildrenOnly);
    if (apiCall) {
        QTimer::singleShot(100, this, &User::checkIfSubscriptionIsAboutToExpire);
        return;
    }

    const int subscriptionTreshold = 15;
    const int nrDays = QDate::currentDate().daysTo(m_info.subscribedUntil.date()) + 1;
    if (nrDays >= 0 && nrDays < subscriptionTreshold)
        emit subscriptionAboutToExpire(nrDays);
#endif
}

void User::checkIfInstallationInfoNeedsUpdate()
{
#ifndef SCRITE_FOSS_BUILD
    static int checkCounter = 0;
    if (checkCounter > 0)
        return;

    if (m_info.isValid()) {
        if (this->findChild<InstallationUpdateRestApiCall *>(QString(),
                                                             Qt::FindDirectChildrenOnly)) {
            QTimer::singleShot(100, this, &User::checkIfInstallationInfoNeedsUpdate);
            return;
        }

        const UserInstallationInfo deviceInfo = [](const UserInfo &info) -> UserInstallationInfo {
            for (const UserInstallationInfo &deviceInfo : info.installations) {
                if (deviceInfo.isValid() && deviceInfo.isCurrent())
                    return deviceInfo;
            }
            return UserInstallationInfo();
        }(m_info);

        if (deviceInfo.isValid()
            && deviceInfo.appVersion == Application::instance()->versionAsString()
#ifdef SCRITE_VARIATION
            && deviceInfo.appVariation == QStringLiteral(SCRITE_VARIATION)
#endif
            && deviceInfo.hostName == Utils::Platform::hostName()
            && deviceInfo.platform == Utils::Platform::typeString()
            && deviceInfo.platformVersion == Utils::Platform::osVersionString()
            && deviceInfo.platformType == Utils::Platform::architectureString())
            return;

        InstallationUpdateRestApiCall *call = new InstallationUpdateRestApiCall(this);
        connect(call, &InstallationUpdateRestApiCall::justIssuedCall, []() { ++checkCounter; });
        call->setAutoDelete(true);
        call->queue(RestApi::instance()->sessionApiQueue());
    }
#endif
}

void User::checkForPromotionText()
{
#ifndef SCRITE_FOSS_BUILD
    if (!m_info.isValid())
        return;

    if (this->findChild<SubscriptionPromotionTextRestApiCall *>(QString(),
                                                                Qt::FindDirectChildrenOnly))
        return;

    SubscriptionPromotionTextRestApiCall *call = new SubscriptionPromotionTextRestApiCall(this);
    connect(call, &SubscriptionPromotionTextRestApiCall::finished, this, [=]() {
        m_promotionData = call->responseData();
        emit promotionCallDataChanged();
        call->deleteLater();
    });
    if (!call->call()) {
        call->deleteLater();
    }
#endif
}

void User::checkIfVersionTypeUseIsAllowed()
{
    if (Application::versionType.isEmpty() || !m_info.isValid()
        || m_info.allowedVersionTypes.contains(Application::versionType)) {
        return;
    }

    emit requestVersionTypeAccess();
}

void User::checkForMessagesNow()
{
#ifndef SCRITE_FOSS_BUILD
    if (!this->isLoggedIn())
        return;

    QTimer::singleShot(100, User::instance(), &User::checkForPromotionText);

    UserMessagesRestApiCall *api =
            this->findChild<UserMessagesRestApiCall *>(QString(), Qt::FindDirectChildrenOnly);
    if (api != nullptr)
        return;

    api = new UserMessagesRestApiCall(this);
    api->setAutoDelete(true);
    connect(api, &UserMessagesRestApiCall::finished, this, [=]() {
        const QJsonArray messages = api->messages();
        if (messages.isEmpty())
            return;

        QList<UserMessage> importantMessages;
        for (const QJsonValue &message : messages) {
            const UserMessage msg(message.toObject());
            if (!m_messages.contains(msg)) {
                m_messages.prepend(UserMessage(message.toObject()));
                if (msg.type == UserMessage::ImportantType)
                    importantMessages.append(msg);
            }
        }

        if (!m_messages.isEmpty())
            m_messages.erase(
                    std::remove_if(m_messages.begin(), m_messages.end(),
                                   [](const UserMessage &msg) { return msg.hasExpired(); }),
                    m_messages.end());

        if (!importantMessages.isEmpty())
            emit notifyImportantMessages(importantMessages);

        emit messagesChanged();
    });
    if (!api->call())
        api->deleteLater();
#endif
}

void User::storeMessages()
{
#ifndef SCRITE_FOSS_BUILD
    if (!this->isLoggedIn())
        return;

    QByteArray messageBytes;
    {
        QDataStream ds(&messageBytes, QIODevice::WriteOnly);
        ds << m_info.id << this->m_messages;
    }
    LocalStorage::store(LocalStorage::userMessages, messageBytes);
#endif
}

void User::loadStoredMessages()
{
#ifndef SCRITE_FOSS_BUILD
    if (!this->isLoggedIn())
        return;

    m_messages.clear();

    const QByteArray messageBytes =
            LocalStorage::load(LocalStorage::userMessages, QByteArray()).toByteArray();
    if (!messageBytes.isEmpty()) {
        QString userId;

        QDataStream ds(messageBytes);
        ds >> userId;

        if (userId != m_info.id) {
            LocalStorage::store(LocalStorage::userMessages, QVariant());
        } else {
            ds >> m_messages;

            if (!m_messages.isEmpty())
                m_messages.erase(
                        std::remove_if(m_messages.begin(), m_messages.end(),
                                       [](const UserMessage &msg) { return msg.hasExpired(); }),
                        m_messages.end());

            if (!m_messages.isEmpty()) {
                QList<UserMessage> importantMessages;
                std::copy_if(m_messages.begin(), m_messages.end(),
                             std::back_inserter(importantMessages), [](const UserMessage &msg) {
                                 return !msg.read && msg.type == UserMessage::ImportantType;
                             });
                if (!importantMessages.isEmpty())
                    emit notifyImportantMessages(importantMessages);
            }
        }
    }

    emit messagesChanged();
#endif
}

void User::loadInfoFromStorage()
{
#ifndef SCRITE_FOSS_BUILD
    const QString token = LocalStorage::load(LocalStorage::loginToken).toString();
    if (!token.isEmpty()) {
        const QByteArray userJson = LocalStorage::load(LocalStorage::user).toByteArray();

        QJsonParseError error;
        const QJsonObject user = QJsonDocument::fromJson(userJson, &error).object();
        if (error.error == QJsonParseError::NoError) {
            this->setInfo(UserInfo(user));
        } else {
            this->setInfo(UserInfo());
        }
    } else {
        this->setInfo(UserInfo());
    }
#endif
}

void User::loadInfoUsingRestApiCall()
{
#ifndef SCRITE_FOSS_BUILD
    UserMeRestApiCall *apiCall =
            this->findChild<UserMeRestApiCall *>(QString(), Qt::FindDirectChildrenOnly);
    if (apiCall)
        return;

    apiCall = new UserMeRestApiCall(this);
    if (!apiCall->call())
        apiCall->deleteLater();
#endif
}

void User::childEvent(QChildEvent *e)
{
    QTimer::singleShot(0, this, &User::busyChanged);

    QObject::childEvent(e);
}

///////////////////////////////////////////////////////////////////////////////

AppFeature::AppFeature(QObject *parent) : QObject(parent)
{
    connect(User::instance(), &User::infoChanged, this, &AppFeature::reevaluate);
}

AppFeature::~AppFeature() { }

bool AppFeature::isEnabled(int feature)
{
    if (User::instance()->isLoggedIn() && User::instance()->info().hasActiveSubscription) {
        return feature < 0 ? false
                           : User::instance()->info().isFeatureEnabled(Scrite::AppFeature(feature));
    }

    return false;
}

bool AppFeature::isEnabled(const QString &featureName)
{
    if (User::instance()->isLoggedIn() && User::instance()->info().hasActiveSubscription) {
        return featureName.isEmpty() ? false
                                     : User::instance()->info().isFeatureNameEnabled(featureName);
    }

    return false;
}

void AppFeature::setFeatureName(const QString &val)
{
    if (m_featureName == val)
        return;

    m_featureName = val;
    emit featureNameChanged();
    this->reevaluate();
}

void AppFeature::setFeature(int val)
{
    if (m_feature == val)
        return;

    m_feature = val;
    emit featureChanged();
    this->reevaluate();
}

void AppFeature::reevaluate()
{
    if (User::instance()->isLoggedIn() && User::instance()->info().hasActiveSubscription) {
        const bool flag1 = m_feature < 0
                ? true
                : User::instance()->info().isFeatureEnabled(Scrite::AppFeature(m_feature));
        const bool flag2 = m_featureName.isEmpty()
                ? true
                : User::instance()->info().isFeatureNameEnabled(m_featureName);
        this->setEnabled(flag1 && flag2);
    } else
        this->setEnabled(false);
}

void AppFeature::setEnabled(bool val)
{
    if (m_enabled == val)
        return;

    m_enabled = val;
    emit enabledChanged();
}
