
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |edn-tree-viewer
  :entries $ {} $ :default
    {} (:init-fn 'edn-tree-viewer.main/main!) (:reload-fn 'edn-tree-viewer.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'edn-tree-viewer.schema/Op
  :files $ {}
    'edn-tree-viewer.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control on-op)
            let
                store $ :store reel
                states $ bind-states-value-op (:states store)
                  fn (cursor payload)
                    schema/Op :states cursor $ decode-map-as payload schema/DataValue
                edit-plugin $ use-prompt (>> states :edit)
                  {} (:text "|Edit data") (:multiline? true)
                    :initial $ format-cirru-edn $ :data store
                    :input-style $ {} (:font-family ui/font-code) (:min-height |50vh) (:font-size 12) (:white-space :pre)
                    :card-style $ {} $ :max-width |66vw
              div
                {}
                  :class-name $ str-spaced css/preset css/global css/column css/fullscreen
                  :style $ {} $ :padding 0
                div
                  {} $ :style $ {} (:padding |8px)
                  button $ {} (:class-name css/button-primary) (:inner-text "|Set Data")
                    :on-click $ fn (event dispatch!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      edit-plugin .show dispatch! $ fn (result)
                        fn-type $ Fn String $ -> Unit
                        match (try-parse-cirru-edn-as result schema/DataValue)
                          (:ok v)
                            on-op $ schema/Op :update-data v
                          (:err _) &unit
                      , &unit
                  respo.comp.space/space-y 0
                comp-edn-tree-viewer (:data store) (:path store)
                  {} $ :border $ str "|1px solid " (ui/hsl 0 0 90)
                edit-plugin .ui
                if dev?
                  Some $ reel.comp.reel/comp-typed-reel (>> states :reel) reel ({}) on-control
                  , None
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            Fn schema/Op $ -> Unit
            -> respo.schema/Component
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns edn-tree-viewer.comp.container $ :require (respo-ui.core :as ui) (respo-ui.css :as css)
          respo.core :refer $ defcomp >> div button
          edn-tree-viewer.config :refer $ dev?
          edn-tree-viewer.core :refer $ comp-edn-tree-viewer
          edn-tree-viewer.schema :as schema
          respo-alerts.core :refer $ use-prompt
          respo.hooks :refer $ bind-states-value-op
    'edn-tree-viewer.config $ %{} 'FileEntry
      :defs $ {}
        'cdn? $ %{} 'CodeEntry
          :code $ quote $ def cdn?
            = |true $ .unwrap-or (get-env |cdn) |false
          :schema $ quote Bool
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/edn-tree-viewer/) (:title "|EDN Tree Viewer") (:icon |http://cdn.tiye.me/logo/memkits.png) (:storage-key |edn-tree-viewer)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns edn-tree-viewer.config
    'edn-tree-viewer.core $ %{} 'FileEntry
      :defs $ {}
        'Scalar $ %{} 'CodeEntry
          :code $ quote $ defunion Scalar String Bool Number Tag Symbol
          :schema $ quote UnionDef
        'comp-edn-tree-viewer $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-edn-tree-viewer (data path styles)
            div
              {}
                :class-name $ str-spaced css/expand css/column
                :style styles
              keyed->
                {} (:class-name css/row)
                  :style $ {} $ :font-size 13
                -> path $ map-indexed $ fn (idx k)
                  keyed-element idx $ span
                    {}
                      :class-name $ str-spaced style-clickable-item style-path-seg
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op $ -> Unit
                          -> Unit
                        d! $ Op :path $ take path (inc idx)
                    comp-literal k
              keyed->
                {} $ :class-name $ str-spaced css/expand css/row style-content
                concat
                  -> path .len inc range $ map $ fn (idx)
                    let
                        found $ get-by-keys data $ take path idx
                      keyed-element idx $ div
                        {} $ :class-name style-entry
                        match found
                          (:some d)
                            match d
                              (Map m)
                                respo.schema/RenderNode :component $ comp-map-keys m (nth path idx)
                                  fn (result d!)
                                    fn-type $ Fn edn-tree-viewer.schema/DataValue
                                      Fn Op $ -> Unit
                                      -> Unit
                                    d! $ Op :path $ -> (take path idx) (&list:append result)
                              (List items)
                                respo.schema/RenderNode :component $ comp-vector-keys items
                                  selected-index $ nth path idx
                                  fn (result d!)
                                    fn-type $ Fn Number
                                      Fn Op $ -> Unit
                                      -> Unit
                                    d! $ Op :path $ -> (take path idx) (&list:append result)
                              _ $ respo.schema/RenderNode :element $ div ({}) (comp-title |Literal)
                                div
                                  {} $ :style $ {} (:padding "|0 6px")
                                  comp-literal d
                          (:none)
                            respo.schema/RenderNode :element $ div ({}) (comp-title |Literal)
                              div
                                {} $ :style $ {} (:padding "|0 6px")
                                comp-literal None
                  []
                    keyed-element -2 $ div
                      {} $ :class-name $ str-spaced css/expand style-end-value
                      code $ {} (:class-name css/font-code)
                        :style $ {} (:line-height |16px) (:font-size 12)
                        :inner-text $ match (peek-in data path)
                          (:some v)
                            match v
                              (Bool b) (str b)
                              (Number n) (str n)
                              (String s) s
                              (Tag t) (str t)
                              (Symbol s) (str s)
                              (Option o) (to-lispy-string o)
                              _ $ format-cirru-edn v
                          (:none) |
                    keyed-element -1 $ div $ {}
                      :style $ {} $ :width 200
          :schema $ quote $ Fn edn-tree-viewer.schema/DataValue (List edn-tree-viewer.schema/DataValue) (Map Tag respo.schema/CssValue) (-> respo.schema/Component) (:features :js-ffi)
        'comp-literal $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-literal (x)
            match (try-decode-map-as x edn-tree-viewer.core/Scalar)
              (:ok s)
                match s
                  (String s)
                    div
                      {} (:class-name css/font-code)
                        :style $ {} (:display :inline-block)
                          :color $ hsl 170 80 60
                      comp-string-preview s
                  (Bool s)
                    span $ {}
                      :inner-text $ str s
                      :class-name css/font-code
                      :style $ {} $ :color (hsl 240 90 50)
                  (Number s)
                    span $ {}
                      :inner-text $ str s
                      :class-name css/font-code
                      :style $ {} $ :color (hsl 0 80 50)
                  (Tag s)
                    span $ {}
                      :inner-text $ str s
                      :class-name css/font-code
                      :style $ {} $ :color (hsl 200 80 70)
                  (Symbol s)
                    span $ {}
                      :inner-text $ str s
                      :class-name css/font-code
                      :style $ {} $ :color (hsl 300 80 70)
              (:err _)
                match
                  try-decode-map-as x $ Set edn-tree-viewer.schema/DataValue
                  (:ok _xs)
                    span $ {}
                      :inner-text $ to-lispy-string x
                      :class-name css/font-code
                      :style $ {} $ :color (hsl 120 80 40)
                  (:err _)
                    <> $ to-lispy-string x
          :schema $ quote $ Fn T (-> respo.schema/Component) (:generics T) (:open :reflect)
        'comp-map-keys $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-map-keys (data selected on-pick)
            div
              {} $ :class-name css/column
              comp-title |Map
              keyed->
                {} (:class-name css/column)
                  :style $ {} $ :padding-bottom 200
                -> data (.to-list)
                  map-indexed $ fn (idx pair)
                    let[] (k v) pair $ keyed-element idx $ div
                      {}
                        :style $ if
                          = (Some k) selected
                          {} $ :background-color $ hsl 0 0 95
                          {}
                        :class-name $ str-spaced style-clickable-item style-pair
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn Op $ -> Unit
                            -> Unit
                          on-pick k d!
                      comp-literal k
                      respo.comp.space/space-x 8
                      comp-preview v
          :schema $ quote $ Fn (Map K V) (Option K)
            Fn K
              Fn Op $ -> Unit
              -> Unit
            -> respo.schema/Component
            :generics K V
        'comp-preview $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-preview (x)
            span
              {} $ :class-name $ str-spaced css/font-code style-preview
              match (try-decode-map-as x String)
                (:ok s)
                  respo.schema/RenderNode :component $ comp-string-preview s
                (:err _)
                  match (try-decode-map-as x edn-tree-viewer.core/Scalar)
                    (:ok _s)
                      respo.schema/RenderNode :component $ comp-literal x
                    (:err _)
                      match
                        try-decode-map-as x $ Map edn-tree-viewer.schema/DataValue edn-tree-viewer.schema/DataValue
                        (:ok _m)
                          respo.schema/RenderNode :element $ <> |Map style-folded
                        (:err _)
                          match
                            try-decode-map-as x $ List edn-tree-viewer.schema/DataValue
                            (:ok xs)
                              respo.schema/RenderNode :element $ if
                                and (every? xs literal?)
                                  <= (.len xs) 5
                                <> $ trim $ format-cirru-edn xs
                                <> |List style-folded
                            (:err _)
                              match
                                try-decode-map-as x $ Set edn-tree-viewer.schema/DataValue
                                (:ok _s)
                                  respo.schema/RenderNode :element $ <> |Set style-folded
                                (:err _)
                                  respo.schema/RenderNode :element $ <> $ to-lispy-string x
          :schema $ quote $ Fn T (-> respo.schema/Component) (:generics T) (:open :reflect)
        'comp-seq-keys $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-seq-keys (data selected on-pick)
            div ({})
              comp-title $ str "|Seq of: " $ .len data
              keyed->
                {} (:class-name css/column)
                  :style $ {} $ :padding-bottom 200
                -> data $ map-indexed $ fn (idx item)
                  keyed-element idx $ div
                    {}
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op $ -> Unit
                          -> Unit
                        on-pick idx d!
                      :style $ if
                        = (Some idx) selected
                        .merge
                          {} (:cursor :pointer) (:padding "|2px 8px")
                          {} $ :background-color $ hsl 0 0 95
                        {} (:cursor :pointer) (:padding "|2px 8px")
                    comp-literal idx
                    respo.comp.space/space-x 4
                    comp-preview item
          :schema $ quote $ Fn (List V) (Option Number)
            Fn Number
              Fn Op $ -> Unit
              -> Unit
            -> respo.schema/Component
            :generics V
        'comp-string-preview $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-string-preview (t)
            div
              {} $ :style $ {} (:display :inline-block) (:max-width |50vw) (:vertical-align :top)
              <> t
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'comp-title $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-title (x)
            div
              {} $ :class-name $ str-spaced css/font-fancy style-title
              <> x
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'comp-vector-keys $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-vector-keys (data selected on-pick)
            div ({})
              comp-title $ str "|Vector of size: " $ to-lispy-string (.len data)
              keyed->
                {} (:class-name css/column)
                  :style $ {} $ :padding-bottom 200
                -> data $ map-indexed $ fn (idx item)
                  keyed-element idx $ div
                    {}
                      :style $ if
                        = (Some idx) selected
                        .merge
                          {} (:cursor :pointer) (:padding "|2px 8px")
                          {} $ :background-color $ hsl 0 0 95
                        {} (:cursor :pointer) (:padding "|2px 8px")
                      :class-name style-clickable-item
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op $ -> Unit
                          -> Unit
                        on-pick idx d!
                    comp-literal idx
                    respo.comp.space/space-x 4
                    comp-preview item
          :schema $ quote $ Fn (List V) (Option Number)
            Fn Number
              Fn Op $ -> Unit
              -> Unit
            -> respo.schema/Component
            :generics V
        'get-by-keys $ %{} 'CodeEntry
          :code $ quote $ defn get-by-keys (data path)
            match (first path)
              (:none) (Some data)
              (:some key)
                let
                    next $ match data
                      (Map m) (get m key)
                      (List items)
                        match key
                          (Number idx) (nth items idx)
                          _ None
                      _ None
                  match next
                    (:some value)
                      recur value $ rest path
                    (:none) None
          :schema $ quote $ Fn edn-tree-viewer.schema/DataValue (List edn-tree-viewer.schema/DataValue)
            -> $ Option edn-tree-viewer.schema/DataValue
          :tests $ [] $ %{} 'TestEntry (:name |nested-edn)
            :code $ quote $ let
                data $ {} $ :items ([] |one |two)
                path $ [] (assert-type :items edn-tree-viewer.schema/DataValue) (assert-type 1 edn-tree-viewer.schema/DataValue)
              assert= (Some |two) (get-by-keys data path)
              assert= (Some |two) (peek-in data path)
              assert= (Some |e)
                peek-in |Hello $ [] 1
              assert= None $ peek-in data $ [] :missing
              assert= (Some None)
                get-by-keys
                  {} $ :value None
                  [] :value
        'literal? $ %{} 'CodeEntry
          :code $ quote $ defn literal? (x)
            match (try-decode-map-as x edn-tree-viewer.core/Scalar)
              (:ok _) true
              (:err _) false
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:open :reflect)
        'peek-in $ %{} 'CodeEntry
          :code $ quote $ defn peek-in (data path)
            match (first path)
              (:none) (Some data)
              (:some key)
                let
                    next $ match data
                      (Map m) (get m key)
                      (List items)
                        match key
                          (Number idx) (nth items idx)
                          _ None
                      (String s)
                        match key
                          (Number idx) (nth s idx)
                          _ None
                      _ None
                  match next
                    (:some value)
                      recur value $ rest path
                    (:none) None
          :schema $ quote $ Fn edn-tree-viewer.schema/DataValue (List edn-tree-viewer.schema/DataValue)
            -> $ Option edn-tree-viewer.schema/DataValue
        'selected-index $ %{} 'CodeEntry
          :code $ quote $ defn selected-index (selected)
            match selected
              (:none) None
              (:some key)
                match (try-decode-map-as key Number)
                  (:ok n) (Some n)
                  (:err _) None
          :schema $ quote $ Fn (Option T)
            -> $ Option Number
            :generics T
          :tests $ [] $ %{} 'TestEntry (:name |keeps-only-numeric-keys)
            :code $ quote $ do
              assert= (Some 2)
                selected-index $ Some 2
              assert= None $ selected-index $ Some |name
              assert= None $ selected-index None
        'style-clickable-item $ %{} 'CodeEntry
          :code $ quote $ defstyle style-clickable-item
            {} $ |&:hover $ {}
              :background-color $ hsl 0 0 95
              :cursor :pointer
          :schema $ quote String
        'style-content $ %{} 'CodeEntry
          :code $ quote $ defstyle style-content
            {} $ |& $ {} (:overflow :auto) (:font-size 13)
              :border-top $ str "|1px solid " $ hsl 0 0 90
              :padding-right |50vw
          :schema $ quote String
        'style-end-value $ %{} 'CodeEntry
          :code $ quote $ defstyle style-end-value
            {} $ |& $ {}
              :border-left $ str "|1px solid " $ hsl 0 0 90
              :padding "|4px 4px"
              :min-width |max-content
              :flex-shrink |0
              :white-space :pre
              :font-family ui/font-code
              :line-height |20px
              :padding-bottom 200
              :padding-right 80
          :schema $ quote String
        'style-entry $ %{} 'CodeEntry
          :code $ quote $ defstyle style-entry
            {} $ |& $ {} (:padding "|4px 0px")
              :border-left $ str "|1px solid " $ hsl 20 70 90
              :overflow :auto
              :flex-shrink |0
          :schema $ quote String
        'style-folded $ %{} 'CodeEntry
          :code $ quote $ defstyle style-folded
            {} $ |& $ {} (:padding "|0 8px") (:border-radius |8px)
              :border $ str "|1px solid " $ hsl 220 90 88
              :background-color $ hsl 220 80 98
          :schema $ quote String
        'style-pair $ %{} 'CodeEntry
          :code $ quote $ defstyle style-pair
            {} $ |& $ {} (:cursor :pointer) (:padding "|2px 8px") (:font-size 11)
          :schema $ quote String
        'style-path-seg $ %{} 'CodeEntry
          :code $ quote $ defstyle style-path-seg
            {} $ |& $ {} (:display :inline-block) (:padding "|0 4px")
          :schema $ quote String
        'style-preview $ %{} 'CodeEntry
          :code $ quote $ defstyle style-preview
            {} $ |& $ {}
              :color $ hsl 0 0 70
              :font-size 12
          :schema $ quote String
        'style-title $ %{} 'CodeEntry
          :code $ quote $ defstyle style-title
            {} $ |& $ {}
              :color $ hsl 0 0 70
              :padding "|0px 4px"
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns edn-tree-viewer.core $ :require
          respo.css :refer $ defstyle
          respo-ui.css :as css
          respo-ui.core :as ui
          respo-ui.core :refer $ hsl
          respo.core :refer $ defcomp <> keyed-> keyed-element div span code
          edn-tree-viewer.schema :refer $ Op
    'edn-tree-viewer.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel
            reel.typed/State :base schema/store :store schema/store :records ([]) :pointer None :stopped? false :display? false :merged? false
          :schema $ quote $ Ref (reel.typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ match op
              (reel.typed/Control control) (reel.typed/apply-control updater @*reel control)
              (edn-tree-viewer.schema/Op action)
                reel.typed/record-op updater @*reel action (generate-id!) (host/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            match
              browser/storage-get $ .unwrap-or (get config/site :storage-key) |edn-tree-viewer
              (:some raw)
                match
                  try-parse-cirru-edn-as raw $ Map Tag schema/DataValue
                  (:ok parsed)
                    dispatch! $ schema/Op :hydrate-storage $ schema/read-store parsed
                  (:err _) &unit
              (:none) &unit
            render-app!
            listen-devtools! |a on-control!
            browser/add-event-listener! |beforeunload $ fn (event) (persist-storage!)
            browser/add-event-listener! |message $ fn (event)
              let
                  source $ contract/expect-string |message $ contract/object-field |message event |data
                match (try-parse-cirru-edn-as source schema/TabMessage)
                  (:ok msg)
                    match msg $
                      :tab-echo value
                      dispatch! $ schema/Op :update-data value
                  (:err _) (host/console-warn! |Not-handled)
            println "|App started."
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state) (:open :decode)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            match (respo.ffi.browser/query-selector |.app)
              (:some el) el
              (:none) (raise "|Missing .app mount target")
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :schema $ quote $ Fn reel.typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            let
                store $ :store @*reel
              browser/storage-set!
                .unwrap-or (get config/site :storage-key) |edn-tree-viewer
                format-cirru-edn $ {}
                  :states $ :states store
                  :data $ :data store
                  :path $ :path store
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ reel.typed/refresh updater @*reel schema/store
                render-app!
                println |Reloaded
                (js-cast hud! (Fn String String (-> Unit) (:features :js-ffi)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit) (:features :js-ffi)))
                , |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*reel on-control! $ fn (op)
                fn-type $ Fn schema/Op $ -> Unit
                dispatch! op
              fn (raw)
                fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                dispatch! $ schema/resolve-op raw
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'snippets $ %{} 'CodeEntry
          :code $ quote $ defn snippets () (println config/cdn?)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns edn-tree-viewer.main $ :require
          respo.core :refer $ render-with! clear-cache!
          edn-tree-viewer.comp.container :refer $ comp-container
          edn-tree-viewer.updater :refer $ updater
          edn-tree-viewer.schema :as schema
          reel.util :refer $ listen-devtools!
          edn-tree-viewer.config :as config
          js-ffi.browser :as browser
          js-ffi.shared :as host
          js-ffi.contract :as contract
          |./calcit.build-errors.mjs :default build-errors
          |bottom-tip :default hud!
    'edn-tree-viewer.schema $ %{} 'FileEntry
      :defs $ {}
        'DataValue $ %{} 'CodeEntry
          :code $ quote $ defunion DataValue (Option edn-tree-viewer.schema/DataValue) Bool Number String Tag Symbol (List edn-tree-viewer.schema/DataValue) (Set edn-tree-viewer.schema/DataValue) (Map edn-tree-viewer.schema/DataValue edn-tree-viewer.schema/DataValue)
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) edn-tree-viewer.schema/DataValue
            :hydrate-storage edn-tree-viewer.schema/Store
            :update-data edn-tree-viewer.schema/DataValue
            :path $ List edn-tree-viewer.schema/DataValue
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp edn-tree-viewer.schema/Op reel.typed/Control
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey edn-tree-viewer.schema/DataValue
            :data edn-tree-viewer.schema/DataValue
            :path $ List edn-tree-viewer.schema/DataValue
          :schema $ quote StructDef
        'TabMessage $ %{} 'CodeEntry
          :code $ quote $ defenum TabMessage (:tab-echo edn-tree-viewer.schema/DataValue)
          :schema $ quote EnumDef
        'read-store $ %{} 'CodeEntry
          :code $ quote $ defn read-store (data)
            match (try-decode-map-as data Store)
              (:ok current) current
              (:err _)
                let
                    legacy $ decode-map-as data $ Map Tag edn-tree-viewer.schema/DataValue
                    states $ match (get legacy :states)
                      (:some v)
                        decode-map-as v $ Map respo.schema/CoordKey edn-tree-viewer.schema/DataValue
                      (:none)
                        assert-type ({}) (Map respo.schema/CoordKey DataValue)
                    path $ match (get legacy :path)
                      (:some v)
                        decode-map-as v $ List edn-tree-viewer.schema/DataValue
                      (:none)
                        assert-type ([]) (List DataValue)
                  match (get legacy :data)
                    (:some value) (Store :states states :data value :path path)
                    (:none) (Store :states states :data None :path path)
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |distinguishes-ui-keys-from-edn-keys)
            :code $ quote $ let
                states $ {}
                  :panel $ {}
                  |panel $ {}
                  2 $ {}
                data $ {} $ false |kept
                path $ [] false
                recovered $ read-store $ .unwrap
                  try-parse-cirru-edn-as
                    format-cirru-edn $ {} (:states states) (:data data) (:path path)
                    Map Tag edn-tree-viewer.schema/DataValue
              assert= states $ :states recovered
              assert= data $ :data recovered
              assert= path $ :path recovered
        'resolve-op $ %{} 'CodeEntry
          :code $ quote $ defn resolve-op (raw) (decode-map-as raw Op)
          :schema $ quote $ Fn Input (-> Op) (:generics Input)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states
              {} $ :cursor $ []
              , :data None :path $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns edn-tree-viewer.schema
    'edn-tree-viewer.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor data)
                assoc store :states $ decode-map-as
                  respo.cursor/update-state-tree (:states store) cursor data
                  Map respo.schema/CoordKey edn-tree-viewer.schema/DataValue
              (:hydrate-storage data) data
              (:update-data data)
                -> store (assoc :data data)
                  assoc :path $ []
              (:path path) (assoc store :path path)
          :schema $ quote $ Fn schema/Store schema/Op String Number (-> schema/Store)
          :tests $ []
            %{} 'TestEntry (:name |data-path-storage)
              :code $ quote $ let
                  data $ {} $ :items ([] |one |two)
                  path $ [] (assert-type :items schema/DataValue) (assert-type 1 schema/DataValue)
                  loaded $ updater schema/store (schema/Op :update-data data) |fixture 0
                  selected $ updater loaded (schema/Op :path path) |fixture 0
                  legacy $ {}
                    :states $ :states selected
                    :data $ :data selected
                    :path $ :path selected
                  recovered $ schema/read-store $ .unwrap
                    try-parse-cirru-edn-as (format-cirru-edn legacy) (Map Tag edn-tree-viewer.schema/DataValue)
                  replaced $ updater recovered (schema/Op :update-data |replacement) |fixture 0
                assert= path $ :path recovered
                assert= data $ :data recovered
                assert= ([]) (:path replaced)
                assert= |replacement $ :data replaced
            %{} 'TestEntry (:name |state-preserves-edn-keys)
              :code $ quote $ let
                  initial schema/store
                  payload $ {} (true |yes) (false |no)
                  updated $ updater initial
                    schema/Op :states ([] :viewer |child 2) payload
                    , |id 0
                  saved $ {}
                    :states $ :states updated
                    :data $ :data updated
                    :path $ :path updated
                  recovered $ schema/read-store $ .unwrap
                    try-parse-cirru-edn-as (format-cirru-edn saved) (Map Tag edn-tree-viewer.schema/DataValue)
                assert= (Some |yes)
                  edn-tree-viewer.core/get-by-keys (:states recovered) ([] :viewer |child 2 :data true)
                assert= (Some |no)
                  edn-tree-viewer.core/get-by-keys (:states recovered) ([] :viewer |child 2 :data false)
                assert= (:data initial) (:data recovered)
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns edn-tree-viewer.updater $ :require (edn-tree-viewer.schema :as schema)
