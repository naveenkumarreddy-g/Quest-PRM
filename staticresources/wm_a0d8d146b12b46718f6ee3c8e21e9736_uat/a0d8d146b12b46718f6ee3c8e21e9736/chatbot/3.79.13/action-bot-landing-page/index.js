"use strict";

function ownKeys(object, enumerableOnly) { var keys = Object.keys(object); if (Object.getOwnPropertySymbols) { var symbols = Object.getOwnPropertySymbols(object); enumerableOnly && (symbols = symbols.filter(function (sym) { return Object.getOwnPropertyDescriptor(object, sym).enumerable; })), keys.push.apply(keys, symbols); } return keys; }

function _objectSpread(target) { for (var i = 1; i < arguments.length; i++) { var source = null != arguments[i] ? arguments[i] : {}; i % 2 ? ownKeys(Object(source), !0).forEach(function (key) { _defineProperty(target, key, source[key]); }) : Object.getOwnPropertyDescriptors ? Object.defineProperties(target, Object.getOwnPropertyDescriptors(source)) : ownKeys(Object(source)).forEach(function (key) { Object.defineProperty(target, key, Object.getOwnPropertyDescriptor(source, key)); }); } return target; }

function _defineProperty(obj, key, value) { if (key in obj) { Object.defineProperty(obj, key, { value: value, enumerable: true, configurable: true, writable: true }); } else { obj[key] = value; } return obj; }

function _typeof(obj) { "@babel/helpers - typeof"; return _typeof = "function" == typeof Symbol && "symbol" == typeof Symbol.iterator ? function (obj) { return typeof obj; } : function (obj) { return obj && "function" == typeof Symbol && obj.constructor === Symbol && obj !== Symbol.prototype ? "symbol" : typeof obj; }, _typeof(obj); }

function _slicedToArray(arr, i) { return _arrayWithHoles(arr) || _iterableToArrayLimit(arr, i) || _unsupportedIterableToArray(arr, i) || _nonIterableRest(); }

function _nonIterableRest() { throw new TypeError("Invalid attempt to destructure non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); }

function _unsupportedIterableToArray(o, minLen) { if (!o) return; if (typeof o === "string") return _arrayLikeToArray(o, minLen); var n = Object.prototype.toString.call(o).slice(8, -1); if (n === "Object" && o.constructor) n = o.constructor.name; if (n === "Map" || n === "Set") return Array.from(o); if (n === "Arguments" || /^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)) return _arrayLikeToArray(o, minLen); }

function _arrayLikeToArray(arr, len) { if (len == null || len > arr.length) len = arr.length; for (var i = 0, arr2 = new Array(len); i < len; i++) { arr2[i] = arr[i]; } return arr2; }

function _iterableToArrayLimit(arr, i) { var _i = arr == null ? null : typeof Symbol !== "undefined" && arr[Symbol.iterator] || arr["@@iterator"]; if (_i == null) return; var _arr = []; var _n = true; var _d = false; var _s, _e; try { for (_i = _i.call(arr); !(_n = (_s = _i.next()).done); _n = true) { _arr.push(_s.value); if (i && _arr.length === i) break; } } catch (err) { _d = true; _e = err; } finally { try { if (!_n && _i["return"] != null) _i["return"](); } finally { if (_d) throw _e; } } return _arr; }

function _arrayWithHoles(arr) { if (Array.isArray(arr)) return arr; }

function asyncGeneratorStep(gen, resolve, reject, _next, _throw, key, arg) { try { var info = gen[key](arg); var value = info.value; } catch (error) { reject(error); return; } if (info.done) { resolve(value); } else { Promise.resolve(value).then(_next, _throw); } }

function _asyncToGenerator(fn) { return function () { var self = this, args = arguments; return new Promise(function (resolve, reject) { var gen = fn.apply(self, args); function _next(value) { asyncGeneratorStep(gen, resolve, reject, _next, _throw, "next", value); } function _throw(err) { asyncGeneratorStep(gen, resolve, reject, _next, _throw, "throw", err); } _next(undefined); }); }; }

// @flow

/* istanbul ignore file */
function onDocumentReady(callback) {
  if (document.readyState === 'complete' || document.readyState === 'interactive') {
    callback();
  } else {
    document.addEventListener('DOMContentLoaded', callback);
  }
}

onDocumentReady(function () {
  var _href$split, _href$split$call;

  var href = window.location.href;
  var cdnUrl = href.includes('localhost') ? 'https://cdn.walkmeqa.com' : href === null || href === void 0 ? void 0 : (_href$split = href.split) === null || _href$split === void 0 ? void 0 : (_href$split$call = _href$split.call(href, '/chatbot')) === null || _href$split$call === void 0 ? void 0 : _href$split$call[0];
  var API_CONFIG = {
    cdnUrl: cdnUrl,
    playerServerApiUrl: "".concat(origin.replace('cdn', 'playerserver'), "/ws"),
    papiUrl: "".concat(origin.replace('cdn', 'papi'))
  };
  var PREFIX = 'wm-ab-';
  var VALUES_LIFE_TIME = 60 * 10;
  var supportedAppTypes = ['START_WALKTHRU', 'START_SMARTWALKTHRU', 'SMARTWALKTHRU', 'WALKTHRU', 'SURVEY', 'SHOUTOUT', 'RESOURCE', 'SHUTTLE', 'WEB_INTEGRATION', 'STORE_DATA'];
  var appTypesWithDataMapping = supportedAppTypes; // According to EUI they all have dataMapping

  var envIdToEnvPath = {
    0: '',
    3: '/test',
    95: '/success',
    32: '/success'
  };
  var params = new URLSearchParams(window.location.search);

  var paramsAreValid = function paramsAreValid(searchParams) {
    var requiredParamKeys = ['userGuid', 'jwt', 'envId', 'botId', 'conversationId', 'dialogId', 'nodeId'];
    return requiredParamKeys.every(function (key) {
      return searchParams.has(key);
    }) && envIdToEnvPath.hasOwnProperty(searchParams.get('envId'));
  };

  var getDialog = /*#__PURE__*/function () {
    var _ref2 = _asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee(_ref) {
      var botId, conversationId, dialogId, envId, jwt, userGuid, idp, url;
      return regeneratorRuntime.wrap(function _callee$(_context) {
        while (1) {
          switch (_context.prev = _context.next) {
            case 0:
              botId = _ref.botId, conversationId = _ref.conversationId, dialogId = _ref.dialogId, envId = _ref.envId, jwt = _ref.jwt, userGuid = _ref.userGuid, idp = _ref.idp;
              url = "".concat(idp ? API_CONFIG.playerServerApiUrl : API_CONFIG.papiUrl, "/chatbot/bots/").concat(botId, "/conversations/").concat(conversationId, "/dialogs/").concat(dialogId);
              return _context.abrupt("return", featchDataFromServer({
                url: url,
                envId: envId,
                jwt: jwt,
                userGuid: userGuid,
                idp: idp
              }));

            case 3:
            case "end":
              return _context.stop();
          }
        }
      }, _callee);
    }));

    return function getDialog(_x) {
      return _ref2.apply(this, arguments);
    };
  }();

  var getNode = function getNode(_ref3) {
    var botId = _ref3.botId,
        conversationId = _ref3.conversationId,
        dialogId = _ref3.dialogId,
        nodeId = _ref3.nodeId,
        envId = _ref3.envId,
        jwt = _ref3.jwt,
        bbCodes = _ref3.bbCodes,
        userGuid = _ref3.userGuid,
        idp = _ref3.idp;
    var url = "".concat(idp ? API_CONFIG.playerServerApiUrl : API_CONFIG.papiUrl, "/chatbot/bots/").concat(botId, "/conversations/").concat(conversationId, "/dialogs/").concat(dialogId, "/nodes/").concat(nodeId);

    if (bbCodes) {
      url = url + "?bbCodes=".concat(bbCodes);
    }

    return featchDataFromServer({
      url: url,
      envId: envId,
      jwt: jwt,
      userGuid: userGuid
    });
  };

  var featchDataFromServer = /*#__PURE__*/function () {
    var _ref5 = _asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee2(_ref4) {
      var url, envId, jwt, userGuid, fetchData;
      return regeneratorRuntime.wrap(function _callee2$(_context2) {
        while (1) {
          switch (_context2.prev = _context2.next) {
            case 0:
              url = _ref4.url, envId = _ref4.envId, jwt = _ref4.jwt, userGuid = _ref4.userGuid;
              _context2.next = 3;
              return new Promise(function (resolve) {
                wmjQuery.ajax({
                  url: url,
                  type: 'GET',
                  beforeSend: function beforeSend(xhr) {
                    xhr.setRequestHeader('content-type', 'application/json');
                    xhr.setRequestHeader('authorization', "Bearer ".concat(jwt));
                    xhr.setRequestHeader('x-wmab-wmenv', envId);
                    xhr.setRequestHeader('x-wmab-systemguid', userGuid);
                  },
                  success: resolve
                });
              });

            case 3:
              fetchData = _context2.sent;
              return _context2.abrupt("return", fetchData);

            case 5:
            case "end":
              return _context2.stop();
          }
        }
      }, _callee2);
    }));

    return function featchDataFromServer(_x2) {
      return _ref5.apply(this, arguments);
    };
  }();

  var normalizeAnswers = function normalizeAnswers(rawAnswers, nodeData) {
    var _nodeData$settings = nodeData.settings,
        settings = _nodeData$settings === void 0 ? {} : _nodeData$settings;
    var app = settings.app;
    var answers = Object.entries(rawAnswers).reduce(function (acc, _ref6) {
      var _ref7 = _slicedToArray(_ref6, 2),
          key = _ref7[0],
          descriptor = _ref7[1];

      if (descriptor && descriptor.type === 'conversationVariable') {
        return _typeof(descriptor.value) === 'object' ? _objectSpread(_objectSpread({}, acc), Object.entries(descriptor.value).reduce(function (innerAcc, _ref8) {
          var _ref9 = _slicedToArray(_ref8, 2),
              innerKey = _ref9[0],
              innerValue = _ref9[1];

          return _objectSpread(_objectSpread({}, innerAcc), {}, _defineProperty({}, innerKey, {
            value: innerValue,
            nodeId: Number(key)
          }));
        }, {})) : acc;
      }

      return _objectSpread(_objectSpread({}, acc), {}, _defineProperty({}, key, _objectSpread(_objectSpread({}, descriptor), {}, {
        nodeId: Number(key)
      })));
    }, {});

    if (appTypesWithDataMapping.includes(app)) {
      var _nodeData$dataMapping = nodeData.dataMapping,
          dataMapping = _nodeData$dataMapping === void 0 ? {} : _nodeData$dataMapping;
      return Object.entries(dataMapping).reduce(function (acc, _ref10) {
        var _ref11 = _slicedToArray(_ref10, 2),
            key = _ref11[0],
            value = _ref11[1];

        return _objectSpread(_objectSpread({}, acc), {}, _defineProperty({}, value, answers[key]));
      }, {});
    }

    return {};
  };

  var runDeployable = /*#__PURE__*/function () {
    var _ref12 = _asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee4(params) {
      var jwt, botId, conversationId, dialogId, envId, nodeId, bbCodes, idp, userGuid, classWalkMeAPI, shoutOutsManager, shuttlesManager, siteConfigManager, appTypeToWmActionHandler, _yield$getDialog, rawAnswers, _ref13, jsonSettings, _ref14, actionBotCustomSettings, rawNode, answers, destinationUrl, accountsToSync, _ref15, syncSwtDataToOtherAccounts, syncSwtDataMatchingRecords, accountsGuids;

      return regeneratorRuntime.wrap(function _callee4$(_context4) {
        while (1) {
          switch (_context4.prev = _context4.next) {
            case 0:
              jwt = params.get('jwt');
              botId = params.get('botId');
              conversationId = params.get('conversationId');
              dialogId = params.get('dialogId');
              envId = params.get('envId');
              nodeId = params.get('nodeId');
              bbCodes = params.get('bbCodes');
              idp = params.get('idp');
              userGuid = params.get('userGuid');
              classWalkMeAPI = window._walkmeInternals.ctx.get('ClassWalkMeAPI');
              shoutOutsManager = window._walkmeInternals.ctx.get('ShoutOutsManager');
              shuttlesManager = window._walkmeInternals.ctx.get('ShuttlesManager');
              siteConfigManager = window._walkmeInternals.ctx.get('SiteConfigManager').get();
              appTypeToWmActionHandler = {
                START_WALKTHRU: function START_WALKTHRU(id) {
                  return classWalkMeAPI.startFlowById(id);
                },
                START_SMARTWALKTHRU: function START_SMARTWALKTHRU(id) {
                  return classWalkMeAPI.startFlowById(id);
                },
                SMARTWALKTHRU: function SMARTWALKTHRU(id) {
                  return classWalkMeAPI.startFlowById(id);
                },
                WALKTHRU: function WALKTHRU(id) {
                  return classWalkMeAPI.startWalkthruById(id);
                },
                SURVEY: function SURVEY(id) {
                  return classWalkMeAPI.startSurveyById(id);
                },
                SHOUTOUT: function SHOUTOUT(id) {
                  return shoutOutsManager.activateById(id);
                },
                RESOURCE: function RESOURCE(id) {
                  return classWalkMeAPI.startContentById(id);
                },
                SHUTTLE: function SHUTTLE(id) {
                  return shuttlesManager.activateById(id);
                }
              };
              _context4.prev = 14;
              _context4.next = 17;
              return getDialog({
                botId: botId,
                conversationId: conversationId,
                dialogId: dialogId,
                envId: envId,
                jwt: jwt,
                idp: idp,
                userGuid: userGuid
              });

            case 17:
              _yield$getDialog = _context4.sent;
              rawAnswers = _yield$getDialog.data;
              _ref13 = siteConfigManager || {}, jsonSettings = _ref13.Custom;
              _ref14 = jsonSettings || {}, actionBotCustomSettings = _ref14.actionbot;
              _context4.next = 23;
              return getNode({
                botId: botId,
                conversationId: conversationId,
                dialogId: dialogId,
                nodeId: nodeId,
                envId: envId,
                jwt: jwt,
                bbCodes: bbCodes,
                idp: idp,
                userGuid: userGuid
              });

            case 23:
              rawNode = _context4.sent;
              answers = normalizeAnswers(rawAnswers, rawNode);

              if (!(rawNode.settings.webSystemGuid && rawNode.settings.destinationUrl && rawNode.settings.permalink)) {
                _context4.next = 34;
                break;
              }

              _context4.next = 28;
              return saveAnswersToStorage(answers, actionBotCustomSettings, rawNode.settings.webSystemGuid);

            case 28:
              refreshGetData(answers, appTypeToWmActionHandler, rawNode, {
                botId: botId,
                conversationId: conversationId,
                dialogId: dialogId
              });
              _context4.next = 31;
              return saveContextData({
                botId: botId,
                conversationId: conversationId,
                dialogId: dialogId,
                nodeId: nodeId,
                envId: envId,
                jwt: jwt
              }, rawNode.settings.permalink, rawNode.settings.webSystemGuid);

            case 31:
              destinationUrl = rawNode.customDestinationUrl ? rawNode.customDestinationUrl : rawNode.settings.destinationUrl;
              location.href = "".concat(destinationUrl).concat(rawNode.settings.permalink);
              return _context4.abrupt("return");

            case 34:
              accountsToSync = [undefined];

              try {
                _ref15 = actionBotCustomSettings || {}, syncSwtDataToOtherAccounts = _ref15.syncSwtDataToOtherAccounts;

                if (syncSwtDataToOtherAccounts && syncSwtDataToOtherAccounts.length) {
                  syncSwtDataMatchingRecords = syncSwtDataToOtherAccounts.filter(function (item) {
                    if (Array.isArray(item.conversationId)) {
                      return item.conversationId.map(Number).indexOf(Number(conversationId)) > -1;
                    }

                    return Number(item.conversationId) === Number(conversationId);
                  });

                  if (syncSwtDataMatchingRecords && syncSwtDataMatchingRecords.length) {
                    accountsGuids = syncSwtDataMatchingRecords.reduce(function (acc, item) {
                      if (item && item.accountGuids && item.accountGuids.length) {
                        return acc.concat(item.accountGuids);
                      }

                      return acc;
                    }, []);
                    accountsToSync = accountsToSync.concat(accountsGuids);
                  }
                }
              } catch (e) {
                console.error(e);
              }

              _context4.next = 38;
              return Promise.all(accountsToSync.map( /*#__PURE__*/function () {
                var _ref16 = _asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee3(account) {
                  return regeneratorRuntime.wrap(function _callee3$(_context3) {
                    while (1) {
                      switch (_context3.prev = _context3.next) {
                        case 0:
                          _context3.next = 2;
                          return saveAnswersToStorage(answers, actionBotCustomSettings, account);

                        case 2:
                        case "end":
                          return _context3.stop();
                      }
                    }
                  }, _callee3);
                }));

                return function (_x4) {
                  return _ref16.apply(this, arguments);
                };
              }()));

            case 38:
              refreshGetData(answers, appTypeToWmActionHandler, rawNode, {
                botId: botId,
                conversationId: conversationId,
                dialogId: dialogId
              });
              _context4.next = 45;
              break;

            case 41:
              _context4.prev = 41;
              _context4.t0 = _context4["catch"](14);
              console.error(_context4.t0);
              console.warn('Unable to launch deployable. Please reload the page or check parameters validity.');

            case 45:
            case "end":
              return _context4.stop();
          }
        }
      }, _callee4, null, [[14, 41]]);
    }));

    return function runDeployable(_x3) {
      return _ref12.apply(this, arguments);
    };
  }();

  var saveAnswersToStorage = /*#__PURE__*/function () {
    var _ref17 = _asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee6(answers, actionBotCustomSettings, account) {
      var clientStorageManager;
      return regeneratorRuntime.wrap(function _callee6$(_context6) {
        while (1) {
          switch (_context6.prev = _context6.next) {
            case 0:
              clientStorageManager = window._walkmeInternals.ctx.get('ClientStorageManager');
              _context6.next = 3;
              return Promise.all(Object.entries(answers).map( /*#__PURE__*/function () {
                var _ref19 = _asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee5(_ref18) {
                  var _ref20, key, value, ttl, swtDataTTL, node;

                  return regeneratorRuntime.wrap(function _callee5$(_context5) {
                    while (1) {
                      switch (_context5.prev = _context5.next) {
                        case 0:
                          _ref20 = _slicedToArray(_ref18, 2), key = _ref20[0], value = _ref20[1];

                          try {
                            swtDataTTL = actionBotCustomSettings && actionBotCustomSettings.swtDataTTL;

                            if (swtDataTTL && swtDataTTL.length) {
                              node = swtDataTTL.find(function (item) {
                                if (Array.isArray(item.nodeId)) {
                                  return item.nodeId.map(Number).indexOf(value.nodeId) > -1;
                                }

                                return Number(item.nodeId) === value.nodeId;
                              });
                              ttl = Number(node && node.ttl);
                            }
                          } catch (e) {
                            console.error(e);
                          }

                          _context5.next = 4;
                          return clientStorageManager.saveData("".concat(PREFIX).concat(key), value, VALUES_LIFE_TIME, account);

                        case 4:
                        case "end":
                          return _context5.stop();
                      }
                    }
                  }, _callee5);
                }));

                return function (_x8) {
                  return _ref19.apply(this, arguments);
                };
              }()));

            case 3:
              _context6.next = 5;
              return clientStorageManager.saveData("".concat(PREFIX, "web-integration"), {
                forceLoad: 1
              }, VALUES_LIFE_TIME, account);

            case 5:
            case "end":
              return _context6.stop();
          }
        }
      }, _callee6);
    }));

    return function saveAnswersToStorage(_x5, _x6, _x7) {
      return _ref17.apply(this, arguments);
    };
  }();

  var saveContextData = /*#__PURE__*/function () {
    var _ref21 = _asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee7(ctxData, permalink, account) {
      var clientStorageManager, resourceId;
      return regeneratorRuntime.wrap(function _callee7$(_context7) {
        while (1) {
          switch (_context7.prev = _context7.next) {
            case 0:
              _context7.prev = 0;
              clientStorageManager = window._walkmeInternals.ctx.get('ClientStorageManager');
              resourceId = Number(permalink.substr(permalink.lastIndexOf('-') + 1));
              _context7.next = 5;
              return clientStorageManager.saveData("".concat(PREFIX, "action-bot-context"), _objectSpread(_objectSpread({}, ctxData), {}, {
                resourceId: resourceId
              }), VALUES_LIFE_TIME, account);

            case 5:
              _context7.next = 9;
              break;

            case 7:
              _context7.prev = 7;
              _context7.t0 = _context7["catch"](0);

            case 9:
            case "end":
              return _context7.stop();
          }
        }
      }, _callee7, null, [[0, 7]]);
    }));

    return function saveContextData(_x9, _x10, _x11) {
      return _ref21.apply(this, arguments);
    };
  }();

  var refreshGetData = function refreshGetData(answers, appTypeToWmActionHandler, rawNode, payloadOptions) {
    var clientStorageManager = window._walkmeInternals.ctx.get('ClientStorageManager');

    var commonEvents = window._walkmeInternals.ctx.get('CommonEvents');

    clientStorageManager.refreshGetData(null, /*#__PURE__*/_asyncToGenerator( /*#__PURE__*/regeneratorRuntime.mark(function _callee8() {
      var nodeSettings, wmActionHandler, payload;
      return regeneratorRuntime.wrap(function _callee8$(_context8) {
        while (1) {
          switch (_context8.prev = _context8.next) {
            case 0:
              nodeSettings = rawNode.settings || {};
              wmActionHandler = appTypeToWmActionHandler[nodeSettings.app];

              if (!(wmActionHandler && nodeSettings.id)) {
                _context8.next = 8;
                break;
              }

              payload = {
                settings: nodeSettings,
                answers: answers,
                options: payloadOptions
              };
              commonEvents.raiseEvent('WM_BOT_DUI_ACTION', payload);

              window.open = function (url) {
                location.href = url;
              };

              _context8.next = 8;
              return wmActionHandler(nodeSettings.id);

            case 8:
            case "end":
              return _context8.stop();
          }
        }
      }, _callee8);
    })));
  };

  var loadUserSnippet = function loadUserSnippet(params, onReadyCallback) {
    window.walkme_ready = onReadyCallback;
    var userGuid = params.get('userGuid');
    var envPath = envIdToEnvPath[params.get('envId')];
    var snippetSrc = "".concat(API_CONFIG.cdnUrl, "/users/").concat(userGuid).concat(envPath, "/walkme_").concat(userGuid, "_https.js");
    var walkmeScript = document.createElement('script');
    walkmeScript.type = 'text/javascript';
    walkmeScript.src = snippetSrc;
    document.body.append(walkmeScript);
  };

  var forceProxyStorage = function forceProxyStorage() {
    var exDate = new Date();
    exDate.setTime(exDate.getTime() + 100000);
    var expireString = '; expires=' + exDate.toUTCString() + '; path=/';

    if (window._walkmeExtension && window._walkmeExtension.storage) {
      document.cookie = 'wm-stt=extension' + expireString;
    } else {
      document.cookie = 'wm-stt=proxy' + expireString;
    }
  };

  if (paramsAreValid(params)) {
    setTimeout(function () {
      forceProxyStorage();
      loadUserSnippet(params, function () {
        return runDeployable(params);
      });
    }, 2000);
  } else {
    console.warn('Required parameter is missing or malformed.');
  }
});
//# sourceMappingURL=index.js.map