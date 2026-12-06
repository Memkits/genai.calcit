
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |genai
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'genai.main/main!) (:mode :js) (:reload-fn 'genai.main/reload!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'genai.main/DispatchOp
    :test-config $ {} (:description |) (:init-fn 'genai.test-config/main!) (:mode :js) (:reload-fn 'genai.test-config/main!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'genai.main/DispatchOp
    :web $ {} (:description |) (:init-fn 'genai.main/web-main!) (:mode :js) (:reload-fn 'genai.main/web-reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'genai.main/DispatchOp
  :files $ {}
    'genai.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store (AppState :result None :loading? false :error-msg None)
          :examples $ []
          :schema $ quote $ Ref AppState
        'AppState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct AppState
            :result $ Option String
            :loading? Bool
            :error-msg $ Option String
          :examples $ []
          :schema $ quote StructDef
        'BrowserFileHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait BrowserFileHost (:type 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'DispatchOp $ %{} 'CodeEntry (:doc "|Web render dispatch 的 Enum 合同；当前回调忽略事件，代表值不发送。")
          :code $ quote $ defenum DispatchOp (:unhandled)
          :examples $ []
          :schema $ quote EnumDef
        'FileInputTargetHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FileInputTargetHost
            :files $ JsNullish JsObject
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'FileReaderHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FileReaderHost
            :onload $ JsNullish $ Fn JsObject (-> Unit)
            :onerror $ JsNullish $ Fn JsObject (-> Unit)
            :result $ JsNullish String
            .read-as-data-url! $ Fn genai.main/FileReaderHost genai.main/BrowserFileHost $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :read-as-data-url! |readAsDataURL
            :writable $ #{} :onerror :onload
          :schema $ quote Trait
        'browser-api-key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn browser-api-key ()
            let
                key |GEMINI_API_KEY
                window-host $ contract/expect-object |window js/window
                raw $ calcit.js/js-get window-host key
              if (js-nullish? raw) None $ Some $ js-ffi.contract/expect-string |GEMINI_API_KEY raw
          :examples $ []
          :schema $ quote $ Fn
            -> $ Option String
            :features :js-ffi
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (result loading? error-msg on-transcribe)
            div
              {} $ :style $ {} (:padding |20px) (:font-family ui/font-normal)
              div
                {} $ :style $ {} (:font-size |24px) (:font-weight |bold) (:margin-bottom |20px)
                <> "|Gemini Audio Transcription"
              div
                {} $ :style $ {}
                if loading?
                  div ({}) (<> "|Transcribing... (Please Wait)")
                  div ({}) (<> "|Select an audio file: ")
                    input $ {} (:type |file) (:accept |audio/*)
                      :on-change $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn DispatchOp $ -> Unit
                          -> Unit
                          :features :js-ffi
                        match
                          event-first-file $ :event e
                          (:none) &unit
                          (:some file) (on-transcribe file)
              match error-msg
                (:some text)
                  Some $ div
                    {} $ :style $ {} (:color |red) (:margin-top |10px)
                    <> text
                (:none) None
              match result
                (:some text)
                  Some $ div
                    {} $ :style $ {} (:margin-top |20px) (:padding |15px) (:border "|1px solid #eee") (:border-radius |4px) (:background-color |#f9f9f9) (:white-space |pre-wrap) (:min-height |100px)
                    <> text
                (:none) None
          :examples $ []
          :schema $ quote $ Fn (Option String) Bool (Option String)
            Fn BrowserFileHost (-> Unit) (:features :js-ffi)
            -> respo.schema/Component
            :features :js-ffi
        'event-first-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn event-first-file (event)
            let
                target $ event :target
              if (js-nullish? target) None $ let
                  input-target $ js-cast target 'genai.main/FileInputTargetHost
                  files $ input-target :files
                if (js-nullish? files) None $ let
                    list-object $ contract/expect-object |input.files files
                    index 0
                    file $ calcit.js/js-get list-object index
                  if (js-nullish? file) None $ Some $ js-cast file 'genai.main/BrowserFileHost
          :examples $ []
          :schema $ quote $ Fn respo.dom/DomEvent
            -> $ Option BrowserFileHost
            :features :js-ffi
        'handle-transcribe! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-transcribe! (client file)
            hint-fn $ Fn sdk/GoogleClientHost BrowserFileHost (-> Unit) (:features :js-ffi) (:async)
            reset! *store $ assoc (assoc @*store :loading? true) :error-msg None
            try
              let
                  base64 $ calcit.js/js-await $ read-as-base64 file
                  mime-type $ .-type file
                  cfg $ sdk/ContentConfig :model |gemini-1.5-flash :contents $ []
                    {} (:role |user)
                      :parts $ [] (sdk/text-part "|请将这段音频转录为简体中文文字。") (sdk/inline-audio base64 mime-type)
                  response $ calcit.js/js-await $ sdk/generate-content! client cfg
                reset! *store $ assoc
                  assoc @*store :result $ sdk/extract-text response
                  , :loading? false
                , &unit
              fn (err) (js/console.error err)
                reset! *store $ assoc (assoc @*store :loading? false) :error-msg $ Some (str err)
                , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn sdk/GoogleClientHost BrowserFileHost (-> Unit) (:features :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (hint-fn Async)
            let
                api-key $ get-env |GEMINI_API_KEY
                base-url $ get-env |GEMINI_BASE_URL
              if (.none? api-key) (raise "|GEMINI_API_KEY not set")
                let
                    key $ .unwrap api-key
                    client $ if (.some? base-url)
                      sdk/new-client-with-base-url key $ .unwrap base-url
                      sdk/new-client key
                    params $ sdk/CreateParams :model |gemini-2.5-flash :input "|Explain how AI works in a few words."
                    interaction $ calcit.js/js-await $ sdk/interactions-create! client params
                    result $ sdk/extract-outputs interaction
                  println |Response: $ .unwrap-or (:text result) |
                  println |Status: $ :status result
                  println |Interaction-id: $ :interaction-id result
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'read-as-base64 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-as-base64 (file)
            hint-fn $ Fn BrowserFileHost (-> String) (:features :js-ffi) (:async)
            js-ffi.contract/expect-string |FileReader-base64 $ calcit.js/js-await $ calcit.js/new js/Promise
              fn (resolve reject)
                let
                    reader $ js-cast (calcit.js/new js/FileReader) 'genai.main/FileReaderHost
                  calcit.js/set! (.-onload reader)
                    fn (e)
                      match
                        js-nullish->option $ .-result reader
                        (:none) (reject "|FileReader completed without a data URL")
                        (:some data-url)
                          if (.includes? data-url |,)
                            resolve $ .unwrap-or
                              nth (split data-url |,) 1
                              , |
                            reject |Invalid-FileReader-data-URL
                      , &unit
                  calcit.js/set! (.-onerror reader)
                    fn (e) (reject e) &unit
                  .read-as-data-url! reader file
          :examples $ []
          :schema $ quote $ Fn BrowserFileHost (-> String) (:features :js-ffi) (:async)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println |reloaded)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render!
              .unwrap $ respo.ffi.browser/query-selector |.app
              comp-container (:result @*store) (:loading? @*store) (:error-msg @*store)
                fn (file)
                  hint-fn $ Fn BrowserFileHost (-> Unit) (:features :js-ffi)
                  let
                      api-key $ match (get-env |GEMINI_API_KEY)
                        (:some key) (Some key)
                        (:none) (browser-api-key)
                    match api-key
                      (:none)
                        do
                          swap! *store assoc :error-msg $ Some "|Missing GEMINI_API_KEY"
                          , &unit
                      (:some key)
                        do
                          handle-transcribe! (sdk/new-client key) file
                          , &unit
              fn (op) &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'web-main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn web-main! () (println "|Web app started.") (render-app!)
            add-watch! *store :rerender $ fn (_next _previous) (render-app!)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'web-reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn web-reload! () (clear-cache!) (render-app!) (println |web-reloaded)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns genai.main
          :require (genai.sdk :as sdk)
            respo.core :refer $ render! clear-cache! defcomp <> div button input span
            respo-ui.core :as ui
            respo.ffi.browser :as dom
            js-ffi.contract :as contract
    'genai.sdk $ %{} 'FileEntry
      :defs $ {}
        'CachedContentHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait CachedContentHost
            :name $ JsNullish String
            :model $ JsNullish String
            :displayName $ JsNullish String
            :createTime $ JsNullish String
            :updateTime $ JsNullish String
            :expireTime $ JsNullish String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'CachesHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait CachesHost
            .create $ Fn genai.sdk/CachesHost JsObject (-> genai.sdk/CachedContentHost) (:async)
            .delete $ Fn genai.sdk/CachesHost JsObject (-> JsObject) (:async)
            .get $ Fn genai.sdk/CachesHost JsObject (-> genai.sdk/CachedContentHost) (:async)
            .list $ Fn genai.sdk/CachesHost (JsNullish JsObject) (-> JsObject) (:async)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'CandidateHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait CandidateHost
            :content $ JsNullish genai.sdk/ContentHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'ChatHistoryTurn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ChatHistoryTurn
            :role $ Option String
            :parts $ Option $ List (Map Tag Dynamic)
          :examples $ []
          :schema $ quote StructDef
        'ChatHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ChatHost
            .getHistory $ Fn genai.sdk/ChatHost $ -> JsObject
            .sendMessage $ Fn genai.sdk/ChatHost JsObject (-> genai.sdk/GenerateResponseHost) (:async)
            .sendMessageStream $ Fn genai.sdk/ChatHost JsObject (-> JsObject) (:async)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'ChatMessageField $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ChatMessageField Tag String
          :examples $ []
          :schema $ quote UnionDef
        'ChatsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ChatsHost
            .create $ Fn genai.sdk/ChatsHost JsObject $ -> genai.sdk/ChatHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'ClientOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientOptions
            :api-key $ Option String
            :vertexai $ Option Bool
            :project $ Option String
            :location $ Option String
            :api-version $ Option String
            :http-options $ Option Dynamic
          :examples $ []
          :schema $ quote StructDef
        'ContentConfig $ %{} 'CodeEntry
          :doc "|config struct for generateContent/generateContentStream, fields: model contents system-instruction thinking-config tools response-modalities response-mime-type abort-signal http-options"
          :code $ quote $ defstruct ContentConfig (:model String) (:contents Dynamic)
            :system-instruction $ Option Dynamic
            :thinking-config $ Option Dynamic
            :tools $ Option $ List Dynamic
            :tool-config $ Option Dynamic
            :response-modalities $ Option $ List String
            :response-mime-type $ Option String
            :cached-content $ Option String
            :abort-signal $ Option host/AbortSignalHost
            :http-options $ Option Dynamic
          :examples $ []
          :schema $ quote StructDef
        'ContentHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ContentHost
            :parts $ JsNullish JsArray
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'ContentOutput $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ContentOutput (:text genai.sdk/TextContent) (:image genai.sdk/ImageContent) (:thought genai.sdk/ThoughtContent) (:function-call genai.sdk/FunctionCallContent) (:function-result genai.sdk/FunctionResultContent)
          :examples $ []
          :schema $ quote EnumDef
        'CountTokensHttpResponse $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum CountTokensHttpResponse (:host JsObject js-ffi.shared/ResponseHost)
            :legacy $ Map Tag Dynamic
          :examples $ []
          :schema $ quote EnumDef
        'CountTokensResponse $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CountTokensResponse
            :totalTokens $ Option Number
            :sdkHttpResponse $ Option genai.sdk/CountTokensHttpResponse
          :examples $ []
          :schema $ quote StructDef
        'CreateCachedContentConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CreateCachedContentConfig
            :ttl $ Option String
            :expire-time $ Option String
            :display-name $ Option String
            :contents $ Option Dynamic
            :system-instruction $ Option Dynamic
            :tools $ Option $ List Dynamic
            :tool-config $ Option Dynamic
            :kms-key-name $ Option String
            :http-options $ Option Dynamic
            :abort-signal $ Option host/AbortSignalHost
          :examples $ []
          :schema $ quote StructDef
        'CreateParams $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CreateParams (:model String) (:input Dynamic)
            :system-instruction $ Option Dynamic
            :previous-interaction-id $ Option String
            :agent $ Option String
            :background $ Option Bool
            :store $ Option Bool
            :generation-config $ Option genai.sdk/GenerationConfig
            :tools $ Option $ List Dynamic
            :response-modalities $ Option $ List String
            :response-format $ Option Dynamic
            :response-mime-type $ Option String
            :abort-signal $ Option host/AbortSignalHost
            :http-options $ Option Dynamic
          :examples $ []
          :schema $ quote StructDef
        'ExtractedInteractionOutput $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ExtractedInteractionOutput
            :text $ Option String
            :function-calls $ List genai.sdk/FunctionCallContent
            :interaction-id String
            :status genai.sdk/InteractionStatus
          :examples $ []
          :schema $ quote StructDef
        'FilesHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FilesHost
            .delete $ Fn genai.sdk/FilesHost JsObject (-> JsObject) (:async)
            .get $ Fn genai.sdk/FilesHost JsObject (-> genai.sdk/UploadedFileHost) (:async)
            .list $ Fn genai.sdk/FilesHost (JsNullish JsObject) (-> JsObject) (:async)
            .upload $ Fn genai.sdk/FilesHost JsObject (-> genai.sdk/UploadedFileHost) (:async)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'FunctionCallContent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FunctionCallContent (:id String) (:name String)
            :arguments $ Map Tag Dynamic
          :examples $ []
          :schema $ quote StructDef
        'FunctionResultContent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FunctionResultContent (:call-id String) (:result Dynamic)
            :is-error $ Option Bool
            :name $ Option String
          :examples $ []
          :schema $ quote StructDef
        'GenerateResponseHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait GenerateResponseHost
            :candidates $ JsNullish JsArray
            :text $ JsNullish String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'GenerationConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct GenerationConfig
            :temperature $ Option Number
            :max-output-tokens $ Option Number
            :top-p $ Option Number
            :top-k $ Option Number
            :candidate-count $ Option Number
            :stop-sequences $ Option $ List String
            :response-mime-type $ Option String
          :examples $ []
          :schema $ quote StructDef
        'GoogleClientHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait GoogleClientHost (:caches 'genai.sdk/CachesHost) (:chats 'genai.sdk/ChatsHost) (:files 'genai.sdk/FilesHost) (:models 'genai.sdk/ModelsHost) (:interactions 'genai.sdk/InteractionsHost)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'HttpResourceScope $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum HttpResourceScope (:collection)
          :examples $ []
          :schema $ quote EnumDef
        'HttpRetryOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct HttpRetryOptions
            :attempts $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'ImageContent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ImageContent
            :data $ Option String
            :mime-type $ Option String
            :uri $ Option String
          :examples $ []
          :schema $ quote StructDef
        'ImageGenConfig $ %{} 'CodeEntry
          :doc "|config struct for generateImages, fields: model prompt number-of-images include-rai-reason abort-signal http-options"
          :code $ quote $ defstruct ImageGenConfig (:model String) (:prompt String)
            :number-of-images $ Option Number
            :include-rai-reason $ Option Bool
            :abort-signal $ Option host/AbortSignalHost
            :http-options $ Option Dynamic
          :examples $ []
          :schema $ quote StructDef
        'Interaction $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Interaction (:id String) (:status genai.sdk/InteractionStatus)
            :outputs $ Option $ List Dynamic
            :model $ Option String
            :created $ Option String
            :updated $ Option String
            :usage $ Option genai.sdk/Usage
          :examples $ []
          :schema $ quote StructDef
        'InteractionOutputHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait InteractionOutputHost (:type 'String)
            :text $ JsNullish String
            :name $ JsNullish String
            :arguments $ JsNullish JsObject
            :id $ JsNullish String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'InteractionResponseHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait InteractionResponseHost
            :outputs $ JsNullish JsArray
            :id 'String
            :status 'String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'InteractionResult $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct InteractionResult (:id String) (:status genai.sdk/InteractionStatus)
            :outputs $ Option $ List (Map Tag Dynamic)
            :model $ Option String
            :created $ Option String
            :updated $ Option String
            :role $ Option String
            :object $ Option String
            :usage $ Option genai.sdk/SdkUsage
          :examples $ []
          :schema $ quote StructDef
        'InteractionStatus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum InteractionStatus (:completed) (:failed) (:in-progress) (:cancelled) (:incomplete) (:requires-action)
          :examples $ []
          :schema $ quote EnumDef
        'InteractionsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait InteractionsHost
            .cancel $ Fn genai.sdk/InteractionsHost String (-> genai.sdk/InteractionResponseHost) (:async)
            .create $ Fn genai.sdk/InteractionsHost JsObject (-> genai.sdk/InteractionResponseHost) (:async)
            .delete $ Fn genai.sdk/InteractionsHost String (-> Dynamic) (:async)
            .get $ Fn genai.sdk/InteractionsHost String (-> genai.sdk/InteractionResponseHost) (:async)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'ListParams $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ListParams
            :page-size $ Option Number
            :page-token $ Option String
            :filter $ Option String
            :query-base $ Option Bool
            :http-options $ Option Dynamic
            :abort-signal $ Option host/AbortSignalHost
          :examples $ []
          :schema $ quote StructDef
        'ModalityTokenUsage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ModalityTokenUsage
            :modality $ Option String
            :tokens $ Option Number
            :extra $ Map Tag Dynamic
          :examples $ []
          :schema $ quote StructDef
        'ModelInfoHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ModelInfoHost
            :name $ JsNullish String
            :displayName $ JsNullish String
            :description $ JsNullish String
            :version $ JsNullish String
            :inputTokenLimit $ JsNullish Number
            :outputTokenLimit $ JsNullish Number
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'ModelsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ModelsHost
            .generateContent $ Fn genai.sdk/ModelsHost JsObject (-> genai.sdk/GenerateResponseHost) (:async)
            .generateContentStream $ Fn genai.sdk/ModelsHost JsObject (-> JsObject) (:async)
            .generateImages $ Fn genai.sdk/ModelsHost JsObject (-> JsObject) (:async)
            .computeTokens $ Fn genai.sdk/ModelsHost JsObject (-> JsObject) (:async)
            .countTokens $ Fn genai.sdk/ModelsHost JsObject (-> JsObject) (:async)
            .get $ Fn genai.sdk/ModelsHost JsObject (-> genai.sdk/ModelInfoHost) (:async)
            .list $ Fn genai.sdk/ModelsHost (JsNullish JsObject) (-> JsObject) (:async)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'PartHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait PartHost
            :text $ JsNullish String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'RequestConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RequestConfig
            :http-options $ Option Dynamic
            :abort-signal $ Option host/AbortSignalHost
          :examples $ []
          :schema $ quote StructDef
        'SdkUsage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SdkUsage
            :total_tokens $ Option Number
            :total_input_tokens $ Option Number
            :input_tokens_by_modality $ Option $ List genai.sdk/ModalityTokenUsage
            :total_cached_tokens $ Option Number
            :total_output_tokens $ Option Number
            :total_tool_use_tokens $ Option Number
            :total_thought_tokens $ Option Number
            :cached_tokens_by_modality $ Option $ List genai.sdk/ModalityTokenUsage
            :output_tokens_by_modality $ Option $ List genai.sdk/ModalityTokenUsage
            :tool_use_tokens_by_modality $ Option $ List genai.sdk/ModalityTokenUsage
          :examples $ []
          :schema $ quote StructDef
        'StreamChunkOutput $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct StreamChunkOutput
            :text $ Option String
            :thinking? Bool
          :examples $ []
          :schema $ quote StructDef
        'TextContent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct TextContent
            :text $ Option String
          :examples $ []
          :schema $ quote StructDef
        'ThoughtContent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ThoughtContent
            :signature $ Option String
            :summary $ Option $ List Dynamic
          :examples $ []
          :schema $ quote StructDef
        'Turn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Turn
            :role $ Option String
            :content Dynamic
          :examples $ []
          :schema $ quote StructDef
        'TypedHttpOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct TypedHttpOptions
            :base-url $ Option String
            :base-url-resource-scope $ Option HttpResourceScope
            :api-version $ Option String
            :headers $ Option $ Map String String
            :timeout $ Option Number
            :extra-body $ Option $ Map String Dynamic
            :retry-options $ Option HttpRetryOptions
          :examples $ []
          :schema $ quote StructDef
        'UploadFile $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion UploadFile String browser/BlobHost
          :examples $ []
        'UploadFileConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct UploadFileConfig
            :name $ Option String
            :mime-type $ Option String
            :display-name $ Option String
            :http-options $ Option Dynamic
            :abort-signal $ Option host/AbortSignalHost
          :examples $ []
          :schema $ quote StructDef
        'UploadedFileHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait UploadedFileHost
            :name $ JsNullish String
            :displayName $ JsNullish String
            :mimeType $ JsNullish String
            :uri $ JsNullish String
            :sizeBytes $ JsNullish String
            :createTime $ JsNullish String
            :expirationTime $ JsNullish String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'Usage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Usage
            :input-tokens $ Option Number
            :output-tokens $ Option Number
            :total-tokens $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'cached-content-config->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn cached-content-config->js (cfg)
            let
                contents $ :contents cfg
                sys $ :system-instruction cfg
                tools-v $ :tools cfg
                tool-config $ :tool-config cfg
              js-object
                :ttl $ option->js $ :ttl cfg
                :expireTime $ option->js $ :expire-time cfg
                :displayName $ option->js $ :display-name cfg
                :contents $ option->js contents
                :systemInstruction $ option->js sys
                :tools $ option->js tools-v
                :toolConfig $ option->js tool-config
                :kmsKeyName $ option->js $ :kms-key-name cfg
                :httpOptions $ option->js $ :http-options cfg
                :abortSignal $ option->js $ :abort-signal cfg
          :examples $ []
          :schema $ quote $ Fn CreateCachedContentConfig (-> JsObject) (:features :js-ffi)
        'caches-create! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn caches-create! (client model cfg)
            hint-fn $ Fn GoogleClientHost String (Option CreateCachedContentConfig) (-> CachedContentHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .create (.-caches client)
              js-object (:model model)
                :config $ option-map->js cfg cached-content-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (Option CreateCachedContentConfig) (-> CachedContentHost) (:features :js-ffi) (:async)
        'caches-delete! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn caches-delete! (client name cfg)
            hint-fn $ Fn GoogleClientHost String (Option RequestConfig) (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .delete (.-caches client)
              js-object (:name name)
                :config $ option-map->js cfg request-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (Option RequestConfig) (-> JsObject) (:features :js-ffi) (:async)
        'caches-get! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn caches-get! (client name cfg)
            hint-fn $ Fn GoogleClientHost String (Option RequestConfig) (-> CachedContentHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .get (.-caches client)
              js-object (:name name)
                :config $ option-map->js cfg request-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (Option RequestConfig) (-> CachedContentHost) (:features :js-ffi) (:async)
        'caches-list! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn caches-list! (client cfg)
            hint-fn $ Fn GoogleClientHost (Option ListParams) (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .list (.-caches client)
              js-object $ :config $ option-map->js cfg list-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost (Option ListParams) (-> JsObject) (:features :js-ffi) (:async)
        'chat-get-history $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn chat-get-history (chat)
            decode-map-as
              map
                decode-map-as
                  tagging-edn $ calcit.js/to-calcit-data (.getHistory chat) true
                  List $ Map Tag Dynamic
                fn (row)
                  select-present-fields row $ [] :role :parts
              List genai.sdk/ChatHistoryTurn
          :examples $ []
          :schema $ quote $ Fn ChatHost
            -> $ List ChatHistoryTurn
            :features :js-ffi
        'chat-send-message! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn chat-send-message! (chat message config)
            hint-fn $ Fn ChatHost Dynamic (Option GenerationConfig) (-> GenerateResponseHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .sendMessage chat $ js-object
              :message $ maybe-to-js-data message
              :config $ option-map->js config generation-config->js
          :examples $ []
          :schema $ quote $ Fn ChatHost Dynamic (Option GenerationConfig) (-> GenerateResponseHost) (:features :js-ffi) (:async)
        'chat-send-message-stream! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn chat-send-message-stream! (chat message config)
            hint-fn $ Fn ChatHost Dynamic (Option GenerationConfig) (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .sendMessageStream chat $ js-object
              :message $ maybe-to-js-data message
              :config $ option-map->js config generation-config->js
          :examples $ []
          :schema $ quote $ Fn ChatHost Dynamic (Option GenerationConfig) (-> JsObject) (:features :js-ffi) (:async)
        'chats-create $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn chats-create (client model config history)
            .create (.-chats client)
              js-object (:model model)
                :config $ option-map->js config generation-config->js
                :history $ option-map->js history history->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (Option GenerationConfig)
            Option $ List ChatHistoryTurn
            -> ChatHost
            :features :js-ffi
        'content-config->js $ %{} 'CodeEntry
          :doc "|converts ContentConfig struct to JS object for SDK calls, maps fields to camelCase JS properties"
          :code $ quote $ defn content-config->js (cfg)
            let
                model $ :model cfg
                contents $ :contents cfg
                sys $ :system-instruction cfg
                thinking $ :thinking-config cfg
                tools-v $ :tools cfg
                tool-config $ :tool-config cfg
                modalities $ :response-modalities cfg
                mime-type $ :response-mime-type cfg
                cached-content $ :cached-content cfg
                signal $ :abort-signal cfg
                http-opts $ :http-options cfg
              js-object (:model model)
                :contents $ maybe-to-js-data contents
                :config $ js-object
                  :systemInstruction $ option->js sys
                  :thinkingConfig $ option->js thinking
                  :tools $ option->js tools-v
                  :toolConfig $ option->js tool-config
                  :responseModalities $ option->js modalities
                  :responseMimeType $ option->js mime-type
                  :cachedContent $ option->js cached-content
                  :abortSignal $ option->js signal
                  :httpOptions $ option->js http-opts
          :examples $ []
          :schema $ quote $ Fn ContentConfig (-> JsObject) (:features :js-ffi)
        'extract-content-parts $ %{} 'CodeEntry
          :doc "|extracts candidates[0].content.parts from a non-streaming generateContent response"
          :code $ quote $ defn extract-content-parts (result)
            let
                data $ decode-map-as
                  tagging-edn $ calcit.js/to-calcit-data result true
                  Map Tag Dynamic
              match
                get-in data $ [] :candidates 0 :content :parts
                (:err error)
                  match error
                    (:missing) None
                    (:shape message) (raise message)
                (:ok value)
                  match (nil->option value)
                    (:none) None
                    (:some parts)
                      Some $ decode-map-as parts $ List (Map Tag Dynamic)
          :examples $ []
          :schema $ quote $ Fn Dynamic
            -> $ Option $ List (Map Tag Dynamic)
            :features :js-ffi
        'extract-image-bytes $ %{} 'CodeEntry
          :doc "|extracts base64 imageBytes from generatedImages[0].image of a generateImages response"
          :code $ quote $ defn extract-image-bytes (result)
            let
                data $ decode-map-as
                  tagging-edn $ calcit.js/to-calcit-data result true
                  Map Tag Dynamic
              match
                get-in data $ [] :generatedImages 0 :image :imageBytes
                (:err error)
                  match error
                    (:missing) None
                    (:shape message) (raise message)
                (:ok value)
                  match (nil->option value)
                    (:none) None
                    (:some bytes)
                      Some $ decode-map-as bytes 'String
          :examples $ []
          :schema $ quote $ Fn JsObject
            -> $ Option String
            :features :js-ffi
        'extract-outputs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn extract-outputs (interaction)
            let
                outputs $ .unwrap-or (:outputs interaction) ([])
                text-output $ first $ filter outputs
                  fn (output)
                    =
                      .unwrap-or (read-string-field output :type) |
                      , |text
                function-outputs $ filter outputs $ fn (output)
                  =
                    .unwrap-or (read-string-field output :type) |
                    , |function_call
                calls $ map function-outputs $ fn (output)
                  decode-map-as
                    select-present-fields output $ [] :id :name :arguments
                    , 'genai.sdk/FunctionCallContent
                text $ read-string-field
                  .unwrap-or text-output $ {}
                  , :text
              ExtractedInteractionOutput :text text :function-calls calls :interaction-id (:id interaction) :status $ :status interaction
          :examples $ []
          :schema $ quote $ Fn InteractionResult (-> ExtractedInteractionOutput)
        'extract-stream-chunk $ %{} 'CodeEntry
          :doc "|extracts text and thinking? from a stream chunk, returns {:text :thinking?} map; handles optional chaining"
          :code $ quote $ defn extract-stream-chunk (chunk)
            let
                data $ decode-map-as
                  tagging-edn $ calcit.js/to-calcit-data chunk true
                  Map Tag Dynamic
                part $ match
                  get-in data $ [] :candidates 0 :content :parts 0
                  (:err error)
                    match error
                      (:missing) None
                      (:shape message) (raise message)
                  (:ok value)
                    match (nil->option value)
                      (:none) None
                      (:some row)
                        Some $ decode-map-as row $ Map Tag Dynamic
                thinking? $ match part
                  (:none) false
                  (:some row)
                    match (get row :thought)
                      (:none) false
                      (:some value)
                        match (nil->option value)
                          (:none) false
                          (:some flag) (decode-map-as flag 'Bool)
                text $ match part
                  (:none)
                    js-nullish->option $ .-text chunk
                  (:some row) (read-string-field row :text)
                fallback $ match text
                  (:some value) (Some value)
                  (:none)
                    match (get data :promptFeedback)
                      (:none) None
                      (:some feedback)
                        match (nil->option feedback)
                          (:none) None
                          (:some raw)
                            read-string-field
                              decode-map-as raw $ Map Tag Dynamic
                              , :blockReason
              StreamChunkOutput :text fallback :thinking? thinking?
          :examples $ []
          :schema $ quote $ Fn GenerateResponseHost (-> StreamChunkOutput) (:features :js-ffi)
        'extract-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn extract-text (result)
            match (extract-content-parts result)
              (:none) None
              (:some parts)
                match (first parts)
                  (:none) None
                  (:some part) (read-string-field part :text)
          :examples $ []
          :schema $ quote $ Fn GenerateResponseHost
            -> $ Option String
            :features :js-ffi
        'files-delete! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn files-delete! (client name cfg)
            hint-fn $ Fn GoogleClientHost String (Option RequestConfig) (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .delete (.-files client)
              js-object (:name name)
                :config $ option-map->js cfg request-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (Option RequestConfig) (-> JsObject) (:features :js-ffi) (:async)
        'files-get! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn files-get! (client name cfg)
            hint-fn $ Fn GoogleClientHost String (Option RequestConfig) (-> UploadedFileHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .get (.-files client)
              js-object (:name name)
                :config $ option-map->js cfg request-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (Option RequestConfig) (-> UploadedFileHost) (:features :js-ffi) (:async)
        'files-list! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn files-list! (client cfg)
            hint-fn $ Fn GoogleClientHost (Option ListParams) (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .list (.-files client)
              js-object $ :config $ option-map->js cfg list-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost (Option ListParams) (-> JsObject) (:features :js-ffi) (:async)
        'files-upload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn files-upload! (client file cfg)
            hint-fn $ Fn GoogleClientHost UploadFile (Option UploadFileConfig) (-> UploadedFileHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .upload (.-files client)
              js-object (:file file)
                :config $ option-map->js cfg upload-file-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost UploadFile (Option UploadFileConfig) (-> UploadedFileHost) (:features :js-ffi) (:async)
        'generate-content! $ %{} 'CodeEntry
          :doc "|async, calls models.generateContent with ContentConfig, returns full response (non-streaming)"
          :code $ quote $ defn generate-content! (client cfg)
            hint-fn $ Fn GoogleClientHost ContentConfig (-> GenerateResponseHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .generateContent (.-models client) (content-config->js cfg)
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost ContentConfig (-> GenerateResponseHost) (:features :js-ffi) (:async)
        'generate-content-stream! $ %{} 'CodeEntry
          :doc "|async, calls models.generateContentStream with ContentConfig, returns stream for js-for-await"
          :code $ quote $ defn generate-content-stream! (client cfg)
            hint-fn $ Fn GoogleClientHost ContentConfig (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .generateContentStream (.-models client) (content-config->js cfg)
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost ContentConfig (-> JsObject) (:features :js-ffi) (:async)
        'generate-images! $ %{} 'CodeEntry
          :doc "|async, calls models.generateImages with ImageGenConfig, returns image generation response"
          :code $ quote $ defn generate-images! (client cfg)
            hint-fn $ Fn GoogleClientHost ImageGenConfig (-> JsObject) (:features :js-ffi) (:async)
            let
                model $ :model cfg
                prompt $ :prompt cfg
                signal $ :abort-signal cfg
                http-opts $ :http-options cfg
                num-images $ .unwrap-or (:number-of-images cfg) 1
                include-rai $ :include-rai-reason cfg
              js-ffi.contract/expect-object |models.generateImages $ calcit.js/js-await $ .generateImages (.-models client)
                js-object (:model model) (:prompt prompt)
                  :config $ js-object (:numberOfImages num-images)
                    :includeRaiReason $ option->js include-rai
                    :httpOptions $ option->js http-opts
                    :abortSignal $ option->js signal
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost ImageGenConfig (-> JsObject) (:features :js-ffi) (:async)
        'generation-config->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn generation-config->js (cfg)
            js-object
              :temperature $ option->js $ :temperature cfg
              :maxOutputTokens $ option->js $ :max-output-tokens cfg
              :topP $ option->js $ :top-p cfg
              :topK $ option->js $ :top-k cfg
              :candidateCount $ option->js $ :candidate-count cfg
              :stopSequences $ option->js $ :stop-sequences cfg
              :responseMimeType $ option->js $ :response-mime-type cfg
          :examples $ []
          :schema $ quote $ Fn GenerationConfig (-> JsObject) (:features :js-ffi)
        'history->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn history->js (history)
            calcit.js/js-array & $ map history $ fn (turn)
              js-object
                :role $ option->js $ :role turn
                :parts $ option->js $ :parts turn
          :examples $ []
          :schema $ quote $ Fn (List ChatHistoryTurn) (-> JsObject) (:features :js-ffi)
        'inline-audio $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn inline-audio (data mime-type)
            {} $ :inline_data $ {} (:data data) (:mime_type mime-type)
          :examples $ []
          :schema $ quote $ Fn String String
            -> $ Map Tag $ Map Tag String
        'input->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn input->js (v)
            match (try-decode-map-as v 'String)
              (:ok text)
                calcit.js/js-array $ js-object (:type |text) (:text text)
              (:err _)
                match
                  try-decode-map-as v $ List Dynamic
                  (:ok xs) (calcit.js/to-js-data xs)
                  (:err _)
                    match
                      try-decode-map-as v $ Map Dynamic Dynamic
                      (:ok m)
                        if (contains? m :type) (calcit.js/to-js-data m)
                          match (get m :content)
                            (:some content)
                              calcit.js/js-array $ js-object (:type |text) (:text content)
                            (:none) (calcit.js/to-js-data m)
                      (:err _) v
          :examples $ []
          :schema $ quote $ Fn T (-> Dynamic) (:generics T) (:features :js-ffi)
        'interactions-cancel! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn interactions-cancel! (client id)
            hint-fn $ Fn GoogleClientHost String (-> InteractionResponseHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .cancel (.-interactions client) id
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (-> InteractionResponseHost) (:features :js-ffi) (:async)
        'interactions-create! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn interactions-create! (client params)
            hint-fn $ Fn GoogleClientHost CreateParams (-> InteractionResult) (:features :js-ffi) (:async)
            normalize-interaction $ calcit.js/js-await $ .create (.-interactions client) (params->js params)
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost CreateParams (-> InteractionResult) (:features :js-ffi) (:async)
        'interactions-delete! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn interactions-delete! (client id)
            hint-fn $ Fn GoogleClientHost String (-> Dynamic) (:features :js-ffi) (:async)
            calcit.js/js-await $ .delete (.-interactions client) id
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (-> Dynamic) (:features :js-ffi) (:async)
        'interactions-get! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn interactions-get! (client id)
            hint-fn $ Fn GoogleClientHost String (-> InteractionResult) (:features :js-ffi) (:async)
            normalize-interaction $ calcit.js/js-await $ .get (.-interactions client) id
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (-> InteractionResult) (:features :js-ffi) (:async)
        'list-config->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn list-config->js (cfg)
            js-object
              :httpOptions $ option->js $ :http-options cfg
              :abortSignal $ option->js $ :abort-signal cfg
              :pageSize $ option->js $ :page-size cfg
              :pageToken $ option->js $ :page-token cfg
              :filter $ option->js $ :filter cfg
              :queryBase $ option->js $ :query-base cfg
          :examples $ []
          :schema $ quote $ Fn ListParams (-> JsObject) (:features :js-ffi)
        'make-abort-signal $ %{} 'CodeEntry
          :doc "|creates AbortController, stores in *abort-control atom, returns signal; pass atom for external abort control"
          :code $ quote $ defn make-abort-signal (*abort-control)
            let
                controller $ js-ffi.shared/abort-controller-create
              reset! *abort-control controller
              js-ffi.shared/abort-signal controller
          :examples $ []
          :schema $ quote $ Fn (Ref Dynamic) (-> host/AbortSignalHost) (:features :js-ffi :state)
        'make-http-options $ %{} 'CodeEntry
          :doc "|creates httpOptions JS object with baseUrl for proxy endpoint"
          :code $ quote $ defn make-http-options (base-url)
            js-object $ :baseUrl base-url
          :examples $ []
          :schema $ quote $ Fn String (-> JsObject) (:features :js-ffi)
        'make-search-tools $ %{} 'CodeEntry
          :doc "|Build tool entries with empty option maps for Google Search and URL Context. Returns None when neither tool is enabled."
          :code $ quote $ defn make-search-tools (search? has-url?)
            let
                tools $ concat
                  if search?
                    [] $ {} $ :googleSearch ({})
                    []
                  if has-url?
                    [] $ {} $ :urlContext ({})
                    []
              if (empty? tools) None $ Some tools
          :examples $ []
          :schema $ quote $ Fn Bool Bool
            -> $ Option $ List
              Map Tag $ Map Tag Unit
        'make-thinking-config $ %{} 'CodeEntry
          :doc "|creates thinkingConfig JS object with thinkingBudget and includeThoughts fields"
          :code $ quote $ defn make-thinking-config (budget include-thoughts?)
            js-object (:thinkingBudget budget) (:includeThoughts include-thoughts?)
          :examples $ []
          :schema $ quote $ Fn Number Bool (-> JsObject) (:features :js-ffi)
        'maybe-to-js-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn maybe-to-js-data (x)
            match
              try-decode-map-as x $ List Dynamic
              (:ok xs) (calcit.js/to-js-data xs)
              (:err _)
                match
                  try-decode-map-as x $ Map Dynamic Dynamic
                  (:ok m) (calcit.js/to-js-data m)
                  (:err _) x
          :examples $ []
          :schema $ quote $ Fn T (-> Dynamic) (:generics T) (:features :js-ffi)
        'messages->contents $ %{} 'CodeEntry
          :doc "|converts Calcit messages [{:role :user/:assistant :content str}] to Gemini contents format [{role parts:[{text}]}]"
          :code $ quote $ defn messages->contents (messages)
            calcit.js/js-array & $ map messages $ fn (message)
              let
                  role $ decode-map-as
                    .unwrap $ get message :role
                    , 'Tag
                  text $ decode-map-as
                    .unwrap $ get message :content
                    , 'String
                js-object
                  :role $ if (= role :assistant) |model |user
                  :parts $ calcit.js/js-array $ js-object (:text text)
          :examples $ []
          :schema $ quote $ Fn
            List $ Map Tag ChatMessageField
            -> JsObject
            :features :js-ffi
        'models-compute-tokens! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn models-compute-tokens! (client model contents config)
            hint-fn $ Fn GoogleClientHost String Dynamic (Option GenerationConfig) (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .computeTokens (.-models client)
              js-object (:model model)
                :contents $ maybe-to-js-data contents
                :config $ option-map->js config generation-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String Dynamic (Option GenerationConfig) (-> JsObject) (:features :js-ffi) (:async)
        'models-count-tokens! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn models-count-tokens! (client model contents config)
            hint-fn $ Fn GoogleClientHost String Dynamic (Option GenerationConfig) (-> CountTokensResponse) (:features :js-ffi) (:async)
            normalize-count-tokens $ calcit.js/js-await $ .countTokens (.-models client)
              js-object (:model model)
                :contents $ maybe-to-js-data contents
                :config $ option-map->js config generation-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String Dynamic (Option GenerationConfig) (-> CountTokensResponse) (:features :js-ffi) (:async)
        'models-get! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn models-get! (client model cfg)
            hint-fn $ Fn GoogleClientHost String (Option RequestConfig) (-> ModelInfoHost) (:features :js-ffi) (:async)
            calcit.js/js-await $ .get (.-models client)
              js-object (:model model)
                :config $ option-map->js cfg request-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost String (Option RequestConfig) (-> ModelInfoHost) (:features :js-ffi) (:async)
        'models-list! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn models-list! (client cfg)
            hint-fn $ Fn GoogleClientHost (Option ListParams) (-> JsObject) (:features :js-ffi) (:async)
            calcit.js/js-await $ .list (.-models client)
              js-object $ :config $ option-map->js cfg list-config->js
          :examples $ []
          :schema $ quote $ Fn GoogleClientHost (Option ListParams) (-> JsObject) (:features :js-ffi) (:async)
        'new-client $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn new-client (api-key)
            js-cast
              calcit.js/new GoogleGenAI $ js-object $ :apiKey api-key
              , 'genai.sdk/GoogleClientHost
          :examples $ []
          :schema $ quote $ Fn String (-> GoogleClientHost) (:features :js-ffi)
        'new-client-with-base-url $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn new-client-with-base-url (api-key base-url)
            js-cast
              calcit.js/new GoogleGenAI $ js-object (:apiKey api-key)
                :httpOptions $ js-object $ :baseUrl base-url
              , 'genai.sdk/GoogleClientHost
          :examples $ []
          :schema $ quote $ Fn String String (-> GoogleClientHost) (:features :js-ffi)
        'new-client-with-options $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn new-client-with-options (options)
            js-cast
              calcit.js/new GoogleGenAI $ js-object
                :apiKey $ option->js $ :api-key options
                :vertexai $ option->js $ :vertexai options
                :project $ option->js $ :project options
                :location $ option->js $ :location options
                :apiVersion $ option->js $ :api-version options
                :httpOptions $ option->js $ :http-options options
              , 'genai.sdk/GoogleClientHost
          :examples $ []
          :schema $ quote $ Fn ClientOptions (-> GoogleClientHost) (:features :js-ffi)
        'normalize-count-tokens $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-count-tokens (value)
            match
              try-decode-map-as value $ Map Dynamic Dynamic
              (:ok map-val)
                let
                    data $ decode-map-as
                      tagging-edn $ calcit.js/to-calcit-data map-val true
                      Map Tag Dynamic
                    total $ get data :totalTokens
                    http $ get data :sdkHttpResponse
                  CountTokensResponse :totalTokens
                    match total
                      (:none) None
                      (:some raw)
                        match (nil->option raw)
                          (:none) None
                          (:some present)
                            Some $ decode-map-as present 'Number
                    , :sdkHttpResponse $ match http
                      (:none) None
                      (:some raw)
                        match (nil->option raw)
                          (:none) None
                          (:some present)
                            Some $ CountTokensHttpResponse :legacy $ decode-map-as present (Map Tag Dynamic)
              (:err _)
                let
                    raw-total $ js-ffi.contract/object-field |CountTokensResponse value |totalTokens
                    raw-http $ js-ffi.contract/object-field |CountTokensResponse value |sdkHttpResponse
                  CountTokensResponse :totalTokens
                    if (js-nullish? raw-total) None $ Some $ js-ffi.contract/expect-number |CountTokensResponse.totalTokens raw-total
                    , :sdkHttpResponse $ if (js-nullish? raw-http) None $ let
                        wrapper $ js-ffi.contract/expect-object |CountTokensResponse.sdkHttpResponse raw-http
                        response $ host/response-host $ js-ffi.contract/object-field |HttpResponse wrapper |responseInternal
                      Some $ CountTokensHttpResponse :host wrapper response
          :examples $ []
          :schema $ quote $ Fn Dynamic (-> CountTokensResponse) (:features :js-ffi)
        'normalize-interaction $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-interaction (value)
            let
                data $ decode-map-as
                  tagging-edn $ calcit.js/to-calcit-data value true
                  Map Tag Dynamic
                fields $ select-present-fields data $ [] :id :status :outputs :model :created :updated :role :object :usage
                status $ read-status $ decode-map-as
                  .unwrap $ get data :status
                  , 'String
                normalized $ match (get fields :usage)
                  (:none) fields
                  (:some usage)
                    assoc fields :usage $ normalize-modality-lists $ select-present-fields
                      decode-map-as usage $ Map Tag Dynamic
                      [] :total_tokens :total_input_tokens :input_tokens_by_modality :total_cached_tokens :total_output_tokens :total_tool_use_tokens :total_thought_tokens :cached_tokens_by_modality :output_tokens_by_modality :tool_use_tokens_by_modality
              decode-map-as (assoc normalized :status status) 'genai.sdk/InteractionResult
          :examples $ []
          :schema $ quote $ Fn Dynamic (-> InteractionResult) (:features :js-ffi)
        'normalize-modality-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-modality-entry (value)
            let
                data $ decode-map-as value $ Map Tag Dynamic
                known $ select-present-fields data $ [] :modality :tokens
                extra $ dissoc (dissoc data :modality) :tokens
              decode-map-as (assoc known :extra extra) 'genai.sdk/ModalityTokenUsage
          :examples $ []
          :schema $ quote $ Fn Input (-> ModalityTokenUsage) (:generics Input)
        'normalize-modality-lists $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-modality-lists (usage)
            decode-map-as
              .fold ([] :input_tokens_by_modality :cached_tokens_by_modality :output_tokens_by_modality :tool_use_tokens_by_modality) usage $ fn (acc key)
                match (get acc key)
                  (:none) acc
                  (:some value)
                    assoc acc key $ .map
                      decode-map-as value $ List Dynamic
                      , normalize-modality-entry
              , 'genai.sdk/SdkUsage
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (-> SdkUsage)
        'option->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn option->js (value)
            match value
              (:some payload) (maybe-to-js-data payload)
              (:none) js/undefined
          :examples $ []
          :schema $ quote $ Fn (Option T) (-> Dynamic) (:generics T) (:features :js-ffi)
        'option-map->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn option-map->js (value convert)
            match value
              (:some payload) (convert payload)
              (:none) js/undefined
          :examples $ []
          :schema $ quote $ Fn (Option T)
            Fn T (-> U) (:features :js-ffi)
            -> Dynamic
            :generics T U
            :features :js-ffi
        'params->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn params->js (p)
            let
                model $ :model p
                input $ :input p
                prev-id $ :previous-interaction-id p
                sys $ :system-instruction p
                gen-cfg $ :generation-config p
                tools-v $ :tools p
                response-modalities $ :response-modalities p
                response-mime-type $ :response-mime-type p
                response-format $ :response-format p
                agent $ :agent p
                background $ :background p
                signal $ :abort-signal p
                http-opts $ :http-options p
              js-object (:model model)
                :input $ input->js input
                :previous_interaction_id $ option->js prev-id
                :system_instruction $ option->js sys
                :agent $ option->js agent
                :background $ option->js background
                :store $ option->js $ :store p
                :config $ match gen-cfg
                  (:some config) (generation-config->js config)
                  (:none) js/undefined
                :tools $ option->js tools-v
                :response_modalities $ option->js response-modalities
                :response_mime_type $ option->js response-mime-type
                :response_format $ option->js response-format
                :abortSignal $ option->js signal
                :httpOptions $ option->js http-opts
          :examples $ []
          :schema $ quote $ Fn CreateParams (-> JsObject) (:features :js-ffi)
        'read-status $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-status (value)
            match value
              |completed $ InteractionStatus :completed
              |failed $ InteractionStatus :failed
              |in_progress $ InteractionStatus :in-progress
              |cancelled $ InteractionStatus :cancelled
              |incomplete $ InteractionStatus :incomplete
              |requires_action $ InteractionStatus :requires-action
              _ $ raise $ str |Unknown-Interaction-status: value
          :examples $ []
          :schema $ quote $ Fn String (-> InteractionStatus)
        'read-string-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-string-field (data field)
            match (get data field)
              (:none) None
              (:some value)
                match (nil->option value)
                  (:none) None
                  (:some text)
                    Some $ decode-map-as text 'String
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) Tag
            -> $ Option String
            :generics V
        'request-config->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn request-config->js (cfg)
            js-object
              :httpOptions $ option->js $ :http-options cfg
              :abortSignal $ option->js $ :abort-signal cfg
          :examples $ []
          :schema $ quote $ Fn RequestConfig (-> JsObject) (:features :js-ffi)
        'select-present-fields $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn select-present-fields (data fields)
            .fold fields (empty data)
              fn (acc field)
                hint-fn $ Fn (Map Tag V) Tag $ -> (Map Tag V)
                match (get data field)
                  (:none) acc
                  (:some value)
                    match (nil->option value)
                      (:none) acc
                      (:some present) (assoc acc field present)
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (List Tag)
            -> $ Map Tag V
            :generics V
        'text-part $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn text-part (text)
            {} $ :text text
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Map Tag String
        'typed-http-options->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn typed-http-options->js (options)
            js-object
              :baseUrl $ option->js $ :base-url options
              :baseUrlResourceScope $ match (:base-url-resource-scope options)
                (:some scope)
                  match scope $
                    :collection
                    , |COLLECTION
                (:none) js/undefined
              :apiVersion $ option->js $ :api-version options
              :headers $ option->js $ :headers options
              :timeout $ option->js $ :timeout options
              :extraBody $ option->js $ :extra-body options
              :retryOptions $ match (:retry-options options)
                (:some retry)
                  js-object $ :attempts $ option->js (:attempts retry)
                (:none) js/undefined
          :examples $ []
          :schema $ quote $ Fn TypedHttpOptions (-> JsObject) (:features :js-ffi)
        'upload-file-config->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn upload-file-config->js (cfg)
            js-object
              :name $ option->js $ :name cfg
              :mimeType $ option->js $ :mime-type cfg
              :displayName $ option->js $ :display-name cfg
              :httpOptions $ option->js $ :http-options cfg
              :abortSignal $ option->js $ :abort-signal cfg
          :examples $ []
          :schema $ quote $ Fn UploadFileConfig (-> JsObject) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns genai.sdk
          :require
            |@google/genai :refer $ GoogleGenAI
            js-ffi.shared :as host
            js-ffi.browser :as browser
    'genai.test-config $ %{} 'FileEntry
      :defs $ {} $ 'main!
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            assert=
              {} (:model |fixture)
                :input $ [] $ {} (:type |text) (:text |hello)
                :background false
                :store false
                :config $ {} (:temperature 0) (:maxOutputTokens 12)
              match
                try-parse-json $ js-ffi.contract/expect-string |request-json $ js/JSON.stringify
                  genai.sdk/params->js $ genai.sdk/CreateParams :model |fixture :input |hello :background (Some false) :store (Some false) :generation-config $ Some
                    genai.sdk/GenerationConfig :temperature (Some 0) :max-output-tokens $ Some 12
                (:ok payload) payload
                (:err message) (raise message)
            assert=
              {} (:model |fixture) (:contents |hello)
                :config $ {} (:systemInstruction |system)
                  :responseModalities $ [] |TEXT
              match
                try-parse-json $ js-ffi.contract/expect-string |content-json $ js/JSON.stringify
                  genai.sdk/content-config->js $ genai.sdk/ContentConfig :model |fixture :contents |hello :system-instruction (Some |system) :response-modalities $ Some ([] |TEXT)
                (:ok payload) payload
                (:err message) (raise message)
            let
                result $ genai.sdk/normalize-interaction $ js-object (:id |fixture-id) (:status |completed) (:unmodeled true)
                  :outputs $ calcit.js/js-array $ js-object (:type |text) (:text |:keyword)
                  :usage $ js-object (:total_tokens 0) (:total_input_tokens nil)
                    :output_tokens_by_modality $ calcit.js/js-array
                    :future_field true
              assert= (Some |:keyword)
                :text $ genai.sdk/extract-outputs result
              assert= |fixture-id $ :id result
              assert= (genai.sdk/InteractionStatus :completed) (:status result)
              assert= (Some 0)
                :total_tokens $ .unwrap $ :usage result
            assert= (Some 0)
              :totalTokens $ genai.sdk/normalize-count-tokens $ js-object (:totalTokens 0) (:cachedContentTokenCount 99)
            assert= None $ genai.sdk/make-search-tools false false
            assert=
              [] $ {} (:role |user)
                :parts $ [] $ {} (:text |hello)
              match
                try-parse-json $ js-ffi.contract/expect-string |history-json $ js/JSON.stringify
                  genai.sdk/history->js $ [] $ genai.sdk/ChatHistoryTurn :role (Some |user) :parts
                    Some $ [] $ {} (:text |hello)
                (:ok payload) payload
                (:err message) (raise message)
            println |Offline-request-config-tests-passed
            assert= (Some |offline-fixture)
              genai.sdk/extract-image-bytes $ js-object $ :generatedImages
                calcit.js/js-array $ js-object $ :image
                  js-object $ :imageBytes |offline-fixture
            assert= None $ genai.sdk/extract-image-bytes $ js-object
            let
                result $ genai.sdk/normalize-interaction $ js-object (:id |typed-fixture) (:status |completed)
                  :usage $ js-object
                    :input_tokens_by_modality $ calcit.js/js-array $ js-object (:modality |text) (:tokens 0) (:future_field |preserve-me)
                    :cached_tokens_by_modality $ calcit.js/js-array $ js-object (:modality |image) (:tokens 2)
                    :output_tokens_by_modality $ calcit.js/js-array $ js-object (:modality |audio) (:tokens 3)
                    :tool_use_tokens_by_modality $ calcit.js/js-array $ js-object
                usage $ .unwrap $ :usage result
                input $ .unwrap $ .first
                  .unwrap $ :input_tokens_by_modality usage
                cached $ .unwrap $ .first
                  .unwrap $ :cached_tokens_by_modality usage
                output $ .unwrap $ .first
                  .unwrap $ :output_tokens_by_modality usage
                tool $ .unwrap $ .first
                  .unwrap $ :tool_use_tokens_by_modality usage
              assert= (Some |text) (:modality input)
              assert= (Some 0) (:tokens input)
              assert= (Some |image) (:modality cached)
              assert= (Some 2) (:tokens cached)
              assert= (Some |audio) (:modality output)
              assert= (Some 3) (:tokens output)
              assert= None $ :modality tool
              assert= None $ :tokens tool
              assert= (Some |preserve-me)
                get (:extra input) :future_field
            let
                rejected $ try
                  do
                    genai.sdk/normalize-interaction $ js-object (:id |bad-usage) (:status |completed)
                      :usage $ js-object $ :input_tokens_by_modality
                        calcit.js/js-array $ js-object $ :tokens |invalid
                    , false
                  fn (error) true
              assert= true rejected
            assert=
              {} $ :httpOptions $ {} (:baseUrl |https://example.invalid) (:baseUrlResourceScope |COLLECTION) (:apiVersion |v1) (:timeout 0)
                :headers $ {} $ :x-example |value
                :extraBody $ {} $ :seed 7
                :retryOptions $ {} $ :attempts 0
              match
                try-parse-json $ js-ffi.contract/expect-string |http-options-json $ js/JSON.stringify
                  genai.sdk/request-config->js $ genai.sdk/RequestConfig :http-options $ Some
                    genai.sdk/typed-http-options->js $ genai.sdk/TypedHttpOptions :base-url (Some |https://example.invalid) :base-url-resource-scope
                      Some $ genai.sdk/HttpResourceScope :collection
                      , :api-version (Some |v1) :headers
                        Some $ {} $ |x-example |value
                        , :timeout (Some 0) :extra-body
                          Some $ {} $ |seed 7
                          , :retry-options $ Some
                            genai.sdk/HttpRetryOptions :attempts $ Some 0
                (:ok payload) payload
                (:err message) (raise message)
            assert= ({})
              match
                try-parse-json $ js-ffi.contract/expect-string |empty-http-options-json $ js/JSON.stringify
                  genai.sdk/typed-http-options->js $ genai.sdk/TypedHttpOptions
                (:ok payload) payload
                (:err message) (raise message)
            assert= None $ genai.sdk/extract-content-parts $ js-object
              :candidates $ calcit.js/js-array $ js-object
                :content $ js-object $ :parts nil
            assert= None $ genai.sdk/extract-image-bytes $ js-object
              :generatedImages $ calcit.js/js-array $ js-object
                :image $ js-object $ :imageBytes nil
            assert= None $ genai.sdk/read-string-field
              decode-map-as
                {} $ :text nil
                Map Tag Dynamic
              , :text
            assert= (Some |ok)
              genai.sdk/read-string-field
                decode-map-as
                  {} $ :text |ok
                  Map Tag Dynamic
                , :text
            assert=
              {} $ :a 1
              genai.sdk/select-present-fields
                decode-map-as
                  {} (:a 1) (:b nil)
                  Map Tag Dynamic
                [] :a :b :c
            let
                counted-nil $ genai.sdk/normalize-count-tokens $ {} (:totalTokens nil) (:sdkHttpResponse nil)
              assert= None $ :totalTokens counted-nil
              assert= None $ :sdkHttpResponse counted-nil
            assert=
              [] $ {} (:type |text) (:text |hi)
              match
                try-parse-json $ js-ffi.contract/expect-string |input-str-json $ js/JSON.stringify (genai.sdk/input->js |hi)
                (:ok payload) payload
                (:err message) (raise message)
            assert= ([] |a |b)
              match
                try-parse-json $ js-ffi.contract/expect-string |input-list-json $ js/JSON.stringify
                  genai.sdk/input->js $ [] |a |b
                (:ok payload) payload
                (:err message) (raise message)
            assert=
              {} (:type |image) (:data |x)
              match
                try-parse-json $ js-ffi.contract/expect-string |input-type-map-json $ js/JSON.stringify
                  genai.sdk/input->js $ {} (:type |image) (:data |x)
                (:ok payload) payload
                (:err message) (raise message)
            assert=
              [] $ {} (:type |text) (:text |hello-map)
              match
                try-parse-json $ js-ffi.contract/expect-string |input-content-map-json $ js/JSON.stringify
                  genai.sdk/input->js $ {} $ :content |hello-map
                (:ok payload) payload
                (:err message) (raise message)
            assert=
              {} $ :foo |bar
              match
                try-parse-json $ js-ffi.contract/expect-string |input-plain-map-json $ js/JSON.stringify
                  genai.sdk/input->js $ {} $ :foo |bar
                (:ok payload) payload
                (:err message) (raise message)
            assert=
              {} $ :raw true
              match
                try-parse-json $ js-ffi.contract/expect-string |input-js-json $ js/JSON.stringify
                  genai.sdk/input->js $ js-object $ :raw true
                (:ok payload) payload
                (:err message) (raise message)
            assert= ([] 1 2)
              match
                try-parse-json $ js-ffi.contract/expect-string |maybe-list-json $ js/JSON.stringify
                  genai.sdk/maybe-to-js-data $ [] 1 2
                (:ok payload) payload
                (:err message) (raise message)
            assert=
              {} $ :k |v
              match
                try-parse-json $ js-ffi.contract/expect-string |maybe-map-json $ js/JSON.stringify
                  genai.sdk/maybe-to-js-data $ {} $ :k |v
                (:ok payload) payload
                (:err message) (raise message)
            assert= |scalar $ genai.sdk/maybe-to-js-data |scalar
            assert=
              {} $ :ok true
              match
                try-parse-json $ js-ffi.contract/expect-string |maybe-js-json $ js/JSON.stringify
                  genai.sdk/maybe-to-js-data $ js-object $ :ok true
                (:ok payload) payload
                (:err message) (raise message)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns genai.test-config
          :require (genai.sdk :as sdk) (js-ffi.contract :as contract)
