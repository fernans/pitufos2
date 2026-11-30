package  {
	
	import flash.display.MovieClip;
	import flash.media.Video;
	import flash.events.Event;
	import flash.events.NetStatusEvent;
	import flash.events.AsyncErrorEvent;
	import flash.net.NetStream;
	import flash.net.NetConnection;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode;
	import flash.display.StageDisplayState;
	import flash.display.StageOrientation;
	import flash.display.Loader;
	import flash.net.URLRequest;
	import flash.events.KeyboardEvent;
	import flash.events.MouseEvent;
	import flash.ui.Keyboard;
	import flash.ui.Mouse;
	import flash.system.Capabilities;

	import org.tuio.*;
	import org.tuio.gestures.*;
	import org.tuio.connectors.*;
	import org.tuio.adapters.MouseTuioAdapter;
	import org.tuio.debug.*;
	import org.tuio.TuioTouchEvent;
	import org.tuio.osc.IOSCConnector;
	import flash.net.URLLoader;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	
	public class Pitufos2 extends MovieClip {
		
		// config
		private var configSaltarinL:Array=new Array();
		private var configSaltarinR:Array=new Array();
		private var configAnuncioL:Array=new Array();
		private var configAnuncioR:Array=new Array();
		private var configBotonL:String;
		private var configBotonR:String;
		private var configBotonLoopIni:Number=0;
		private var configBotonLoopFin:Number=0;
		
		private var saltarinL:NetStream;
		private var saltarinR:NetStream;
		private var lastSaltarinL:Number=0;
		private var lastSaltarinR:Number=0;
		private var lastAnuncioL:Number=0;
		private var lastAnuncioR:Number=0;
		private var anuncioL:NetStream;
		private var anuncioR:NetStream;
		private var vidAnuncioL:Video;
		private var vidAnuncioR:Video;
		private var botonL:Loader;
		private var botonR:Loader;
		
		private var pressedR:Boolean=false;
		private var pressedL:Boolean=false;
		
		private var modoNormal:Boolean=true;
		private var pitufoBase:MovieClip=new PitufoBase();
		private var pitufoBoca:MovieClip=new PitufoBoca();
		
		private var conn:IOSCConnector=null;
		private var tc:TuioClient=null;
		private var tmanager:TuioManager=null;
		private var td:TuioDebug=null;
		private var mta:MouseTuioAdapter=null;
		
		public function Pitufos2() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, preinit);
		}
		
		public function preinit(e:Event=null) {
			var config:URLLoader=new URLLoader();
			config.addEventListener(Event.COMPLETE, parseConfig);
			config.load(new URLRequest("config.xml"));
		}
		
		public function parseConfig(e:Event) {
			var l:URLLoader=(e.target as URLLoader);
			if (l!=null) {
				var doc:XMLDocument=new XMLDocument(l.data);
				var node:XMLNode=doc.firstChild;
				while (node!=null) {
					if (node.localName!=null) {
						trace(node.localName);
						if (node.localName.toLocaleLowerCase()=="saltarin") {
							if (node.attributes.videoL!=null) this.configSaltarinL.push(node.attributes.videoL);
							if (node.attributes.videoR!=null) this.configSaltarinR.push(node.attributes.videoR);
						}
						if (node.localName.toLocaleLowerCase()=="anuncio") {
							if (node.attributes.videoL!=null) this.configAnuncioL.push(node.attributes.videoL);
							if (node.attributes.videoR!=null) this.configAnuncioR.push(node.attributes.videoR);
						}
						if (node.localName.toLocaleLowerCase()=="boton") {
							if (node.attributes.swfL!=null) this.configBotonL=node.attributes.swfL;
							if (node.attributes.swfR!=null) this.configBotonR=node.attributes.swfR;
							if (!isNaN(Number(node.attributes.loopini))) this.configBotonLoopIni=Number(node.attributes.loopini);
							if (!isNaN(Number(node.attributes.loopfin))) this.configBotonLoopFin=Number(node.attributes.loopfin);
						}
					}
					node=node.nextSibling;
				}
				init();
			}			
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			this.rotation=90;
			this.x=1050;
			stage.align=StageAlign.TOP;
			stage.scaleMode=StageScaleMode.SHOW_ALL;
			stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
			
			
			if (!Capabilities.isDebugger) Mouse.hide();
			
			var nc:NetConnection=new NetConnection(); nc.connect(null);
			var vid:Video;
			// crate NSs
			saltarinL=new NetStream(nc);
			saltarinL.addEventListener(NetStatusEvent.NET_STATUS, netStatus);
			saltarinL.addEventListener(AsyncErrorEvent.ASYNC_ERROR, asyncErrorHandler);
			saltarinL.client=this;
			saltarinR=new NetStream(nc);
			saltarinR.addEventListener(NetStatusEvent.NET_STATUS, netStatus);
			saltarinR.addEventListener(AsyncErrorEvent.ASYNC_ERROR, asyncErrorHandler);
			saltarinR.client=this;
			anuncioL=new NetStream(nc);
			anuncioL.addEventListener(NetStatusEvent.NET_STATUS, netStatus);
			anuncioL.addEventListener(AsyncErrorEvent.ASYNC_ERROR, asyncErrorHandler);
			anuncioL.client=this;
			anuncioR=new NetStream(nc);
			anuncioR.addEventListener(NetStatusEvent.NET_STATUS, netStatus);
			anuncioR.addEventListener(AsyncErrorEvent.ASYNC_ERROR, asyncErrorHandler);
			anuncioR.client=this;
			
			// create Videos
			vid=new Video(700,1050); vid.attachNetStream(saltarinL);
			lanzarVideo(saltarinL,this.configSaltarinL, -1);
			saltarinL.pause();
			vid.x=(stage.stageWidth*0.5)-700;
			addChild(vid);
			vid=new Video(700,1050); vid.attachNetStream(saltarinR);
			lanzarVideo(saltarinR,this.configSaltarinR, -1);
			saltarinR.pause();
			vid.x=(stage.stageWidth*0.5);
			addChild(vid);
			vidAnuncioL=new Video(700,1050); vidAnuncioL.attachNetStream(anuncioL);
			lanzarVideo(anuncioL,this.configAnuncioL, -1);
			anuncioL.pause();
			vidAnuncioL.x=(stage.stageWidth*0.5)-700;
			vidAnuncioL.visible=false;
			addChild(vidAnuncioL);
			vidAnuncioR=new Video(700,1050); vidAnuncioR.attachNetStream(anuncioR);
			lanzarVideo(anuncioR,this.configAnuncioR, -1);
			vidAnuncioR.x=(stage.stageWidth*0.5);
			vidAnuncioR.visible=false;
			addChild(vidAnuncioR);
			// crear botones
			botonL=new Loader(); botonL.load(new URLRequest(this.configBotonL));
			botonL.x=(stage.stageWidth*0.5)-700;
			//botonL.addEventListener(MouseEvent.MOUSE_DOWN, pressL);
			//botonL.addEventListener(TuioTouchEvent.TOUCH_DOWN, pressL);
			hideL.addEventListener(TuioTouchEvent.TOUCH_DOWN, pressL);
			botonL.addEventListener(Event.ENTER_FRAME, botonFrame);
			addChild(botonL);
			botonR=new Loader(); botonR.load(new URLRequest(this.configBotonR));
			botonR.x=(stage.stageWidth*0.5);
			//botonR.addEventListener(MouseEvent.MOUSE_DOWN, pressR);
			//botonR.addEventListener(TuioTouchEvent.TOUCH_DOWN, pressR);
			hideR.addEventListener(TuioTouchEvent.TOUCH_DOWN, pressR);
			botonR.addEventListener(Event.ENTER_FRAME, botonFrame);
			addChild(botonR);
			
			// pitufo (especial)
			pitufoBase.visible=false;
			addChild(pitufoBase);
			pitufoBoca.visible=false;
			addChild(pitufoBoca);

			// start saltarines
			saltarinL.seek(0);saltarinL.resume();
			saltarinR.seek(0);saltarinR.resume();
			
			this.setChildIndex(this.hideL,this.numChildren-1);
			this.setChildIndex(this.hideR,this.numChildren-1);
			
			// teclas
			stage.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
			
			// TUIO
			//conn=new UDPConnector();
			conn=new LCConnector();
			this.tc = new TuioClient(conn); // UDP en AIR? (nope)
			this.tmanager = TuioManager.init(stage);
			this.tc.addListener(tmanager);
			
			TuioManager.getInstance().doubleTapTimeout=500;
			TuioManager.getInstance().doubleTapDistance=100;
			TuioManager.getInstance().holdTimeout=1000;
			mta = new MouseTuioAdapter(stage);
			mta.addListener(tmanager);
			if (Capabilities.isDebugger) {
				td=TuioDebug.init(stage);
				tc.addListener(td);		// solo para DEBUG
				mta.addListener(td);
			}
			
			stage.nativeWindow.addEventListener(Event.CLOSE, closeApplication, false, 0, true);
		}
		
		function closeApplication(e:Event):void
		{
			trace("saliendo");
			tc.removeListener(tmanager);
			tc.removeListener(td);
			mta.removeListener(tmanager);
			mta.removeListener(td);
			mta.disableAdapter();
			if ((this.conn as UDPConnector)!=null) (this.conn as UDPConnector).close();
		}
		
		
		public function tecla(e:KeyboardEvent=null) {
			if (e.keyCode==Keyboard.ESCAPE) {
				trace("press ESC");
				stage.nativeWindow.close();
			}
			if (e.keyCode==Keyboard.LEFT) pressL();
			if (e.keyCode==Keyboard.RIGHT) pressR();
			
			if (e.keyCode==Keyboard.ENTER) {
				if (this.modoNormal) {
					// entrar en pitufo especial
					modoNormal=false;
					// detener anuncios y saltarines (y botones)
					saltarinL.pause();
					saltarinR.pause();
					anuncioL.pause();
					anuncioR.pause();
					botonL.visible=false;
					botonR.visible=false;
					// mostrar pitufo especial
					pitufoBase.visible=true;
					pitufoBoca.visible=true;
				} else {
					// volver a modo normal
					modoNormal=true;
					// mostrar anuncios y saltarines (y botones)
					saltarinL.resume();
					saltarinR.resume();
					anuncioL.resume();
					anuncioR.resume();
					botonL.visible=true;
					botonR.visible=true;
					// ocultar pitufo especial
					pitufoBase.visible=false;
					pitufoBoca.visible=false;
				}
			}
		}
		
		function botonFrame(e:Event=null) {
			var b:MovieClip=getFirstChild(e.target as Loader);
			if (b!=null) {
				if (b.currentFrame==this.configBotonLoopFin) b.gotoAndPlay(configBotonLoopIni);
				if (b.currentFrame==this.totalFrames) {b.gotoAndStop(1);b.visible=false;}
			}
		}
		function getFirstChild(l:Loader):MovieClip {
			var r:MovieClip=null;
			if (l!=null) {
				r=l.content as MovieClip;
				//if (r!=null && r.numChildren>0) r=r.getChildAt(0) as MovieClip;
			}
			return r;
		}
		
		public function onXMPData(infoObject:Object):void {}
		function asyncErrorHandler(Event:AsyncErrorEvent):void {  
			//trace(event.text);  // this will handle any errors with video playback  
		}  
		public function onMetaData(newMeta:Object):void {  
			//trace("Metadata: duration=" + newMeta.duration + " width=" + newMeta.width + " height=" + newMeta.height + " framerate=" + newMeta.framerate);  // traces what it says  
			//duration = newMeta.duration;  // set the duration variable to the newMeta's duration  
		} 
		public function onPlayStatus(status:Object):void {
		}
		
		function netStatus(event:NetStatusEvent):void  {  
			//trace(event.info.code);  // this will handle any events that are fired when the video is playing back  
			switch(event.info.code)  //  switch statement to handle the various events with the NetConnection  
			{  
				/*
				case "NetStream.Buffer.Full":  //  when our buffer is full fire the code below  
					ns.bufferTime = 10;  // set buffer time to 10 seconds  
					Tweener.addTween(videoPreloader, {alpha:0, time:.3});  // tween videoPreloaders alpha to 0  
				break;  
				case "NetStream.Buffer.Empty":  //  when our buffer is empty fire the code below  
					ns.bufferTime = 10;  // set buffer time to 10 seconds  
					Tweener.addTween(videoPreloader, {alpha:1, time:.3});  // tween videoPreloaders alpha to 1  
				break;  
				case "NetStream.Play.Start":  //  when our video starts playing we fire the code below  
					ns.bufferTime = 10;  // set the buffer time to 10 seconds  
					Tweener.addTween(videoPreloader, {alpha:1, time:.3});  //  tween videoPreloaders alpha to 1  
				break;  
				case "NetStream.Seek.Notify":  // when you seek with the scrubber it sends a notify signal of the time  
					ns.bufferTime = 10;  // set the buffer time to 10 seconds  
					Tweener.addTween(videoPreloader, {alpha:1, time:.3});  //  tween videoPreloaders alpha to 1  
				break;  
				case "NetStream.Seek.InvalidTime":  // when you release the scrubber ahead of the video that has been loaded, you get this error.  it will jump you back to the last frame that has been loaded  
					ns.bufferTime = 10;  // set the buffer time to 10 seconds  
					Tweener.addTween(videoPreloader, {alpha:1, time:.3});  //  tween videoPreloaders alpha to 1  
				break;  
				//*/
				case "NetStream.Play.Stop":  // when you reach the end of the video  
					//Tweener.addTween(videoPreloader, {alpha:0, time:.3});  //  tween videoPreloaders alpha to 0  
					var ns:NetStream=(event.target as NetStream);
					if (ns!=null) {ns.pause();ns.seek(0);}
					if (ns==saltarinR) {
						if (pressedR) {
							ns=anuncioR;
							vidAnuncioR.visible=true;
						}
					} else if (ns==saltarinL) {
						if (pressedL) {
							ns=anuncioL;
							vidAnuncioL.visible=true;
						}
					} else if (ns==anuncioR) {
						ns=saltarinR;
						pressedR=false;
						var bR:MovieClip=getFirstChild(botonR);
						if (bR!=null) {
							bR.visible=true;
							bR.gotoAndPlay(1);
						}
						vidAnuncioR.visible=false;
					} else if (ns==anuncioL) {
						ns=saltarinL;
						pressedL=false;
						var bL:MovieClip=getFirstChild(botonL);
						if (bL!=null) {
							bL.visible=true;
							bL.gotoAndPlay(1);
						}
						vidAnuncioL.visible=false;
					}
					if (ns!=null) {
						if (ns==saltarinL) {
							// elegir video
							lastSaltarinL=lanzarVideo(ns,this.configSaltarinL,this.lastSaltarinL);
						} else if (ns==saltarinR) {
							lastSaltarinR=lanzarVideo(ns,this.configSaltarinR,this.lastSaltarinR);
						} else if (ns==anuncioR) {
							lastAnuncioR=lanzarVideo(ns,this.configAnuncioR,this.lastAnuncioR);
						} else if (ns==anuncioL) {
							lastAnuncioL=lanzarVideo(ns,this.configAnuncioL,this.lastAnuncioL);
						} else {
							// restart NS-video (anuncio)
							ns.pause();  // pause the video
							ns.seek(0);  // seek the video to the first frame
							ns.resume();
						}
					}
				break;  
			}  
		}  
		
		public function lanzarVideo(ns:NetStream, lista:Array, last:Number):Number {
			var nuevo:Number;
			do {
				nuevo=Math.floor(Math.random()*lista.length);
			} while (nuevo==last && lista.length>1);
			ns.play(lista[nuevo] as String);
			return nuevo;
		}
		
		public function pressR(e:Event=null) {
			if (!pressedR) {
				pressedR=true;
				var b:MovieClip=getFirstChild(botonR);
				if (b!=null) b.gotoAndPlay(this.configBotonLoopFin+1);
			} else {
				// double-or-triple click
				var nse:NetStatusEvent=new NetStatusEvent(NetStatusEvent.NET_STATUS,false,false,{code:"NetStream.Play.Stop"});
				saltarinR.dispatchEvent(nse);
			}
		}
		public function pressL(e:Event=null) {
			if (!pressedL) {
				pressedL=true;
				var b:MovieClip=getFirstChild(botonL);
				if (b!=null) b.gotoAndPlay(this.configBotonLoopFin+1);
			} else {
				// double-or-triple click
				var nse:NetStatusEvent=new NetStatusEvent(NetStatusEvent.NET_STATUS,false,false,{code:"NetStream.Play.Stop"});
				saltarinL.dispatchEvent(nse);
			}
		}
		
	} // end-class
	
} // end-package
