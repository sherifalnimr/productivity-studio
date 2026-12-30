import Cocoa
import Vision
import PDFKit
import UniformTypeIdentifiers
let root = Bundle.main.bundleURL.deletingLastPathComponent()
let app = NSApplication.shared
let win = NSWindow(contentRect:NSRect(x:0,y:0,width:760,height:560),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
func extract(_ url:URL) throws -> String {
 guard let pdf=PDFDocument(url:url), !pdf.isLocked else {throw NSError(domain:"Studio",code:1,userInfo:[NSLocalizedDescriptionKey:"Choose an unlocked PDF."])}
 var text=""
 for i in 0..<pdf.pageCount {
  try autoreleasepool {
   guard let page=pdf.page(at:i) else {throw CocoaError(.fileReadCorruptFile)}
   let size=page.bounds(for:.mediaBox).size
   let scale=2400/max(1,size.width,size.height)
   let image=page.thumbnail(of:NSSize(width:size.width*scale,height:size.height*scale),for:.mediaBox)
   guard let cg=image.cgImage(forProposedRect:nil,context:nil,hints:nil) else {throw CocoaError(.fileReadCorruptFile)}
   let req=VNRecognizeTextRequest()
   req.recognitionLevel = .accurate
   req.automaticallyDetectsLanguage=true
   try VNImageRequestHandler(cgImage:cg).perform([req])
   text+="Page \(i+1)\n"+(req.results ?? []).compactMap{$0.topCandidates(1).first?.string}.joined(separator:"\n")+"\n\n"
  }
 }
 return text
}
if CommandLine.arguments.contains("--test") {
 let d=PDFDocument()
 let im=NSImage(size:NSSize(width:600,height:240))
 im.lockFocus(); NSColor.white.setFill(); NSRect(x:0,y:0,width:600,height:240).fill()
 ("PRODUCTIVITY STUDIO" as NSString).draw(at:NSPoint(x:20,y:100),withAttributes:[.font:NSFont.systemFont(ofSize:40),.foregroundColor:NSColor.black]);im.unlockFocus()
 d.insert(PDFPage(image:im)!,at:0)
 let url=URL(fileURLWithPath:"work/sample.pdf")
 precondition(d.write(to:url));print(try extract(url));exit(0)
}
class Controller:NSObject,NSApplicationDelegate {
 var paths=[String]()
 let status=NSTextField(labelWithString:"")
 func label(_ s:String,_ y:Int,_ size:CGFloat){
  let t=NSTextField(labelWithString:s);t.font = .systemFont(ofSize:size,weight:.semibold)
  t.frame=NSRect(x:30,y:y,width:700,height:Int(size*1.6));win.contentView!.addSubview(t)
 }
 func row(_ title:String,_ names:[String],_ y:Int){
  label(title,y+41,13)
  for (i,name) in names.enumerated(){
   let btn=NSButton(title:name,target:self,action:#selector(runTool(_:)))
   btn.bezelStyle = .rounded
   btn.frame=NSRect(x:24+i*143,y:y,width:141,height:36)
   btn.tag=paths.count;paths.append(name);win.contentView!.addSubview(btn)
  }
 }
 func applicationDidFinishLaunching(_ n:Notification){
  win.title="Productivity Studio"
  label("Productivity Studio",496,31)
  row("Documents & data",["WordCraft","GridCraft","DeckCraft","LibreOffice","PdfCraft"],410)
  row("Photography & publishing",["PhotoCraft","LightCraft","VectorCraft","DesignCraft","Craft Anything"],330)
  row("Motion & audio",["FilmCraft","EffectCraft","AniCraft","SoundCraft","kdenlive"],250)
  row("3D, recording & library",["CADCraft","MaterialCraft","TextureCraft","OBS","ArtCraft Launcher"],170)
  row("PDF & reference",["Assemble PDF","Scan to text","Format guide"],90)
  status.frame=NSRect(x:30,y:26,width:700,height:45);status.maximumNumberOfLines=2
  status.stringValue="Scan to text uses on-device OCR to save a PDF as plain text."
  win.contentView!.addSubview(status)
  win.center();win.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true)
 }
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{return true}
 @objc func runTool(_ button:NSButton){
  let name=paths[button.tag]
  if name=="Scan to text" {
   let p=NSOpenPanel();p.allowedContentTypes=[.pdf]
   guard p.runModal() == .OK,let url=p.url else{return}
   let s=NSSavePanel();s.allowedContentTypes=[.plainText];s.nameFieldStringValue=url.deletingPathExtension().lastPathComponent+".txt"
   guard s.runModal() == .OK,let dest=s.url else{return}
   button.isEnabled=false;status.stringValue="Recognizing text… Keep this window open."
   DispatchQueue.global().async{
    let result=Result{try extract(url).write(to:dest,atomically:true,encoding:.utf8)}
    DispatchQueue.main.async{
     button.isEnabled=true
     switch result {case .success:self.status.stringValue="Saved "+dest.lastPathComponent+" • Review OCR accuracy before use."
      case .failure(let e):self.status.stringValue=e.localizedDescription}
    }
   }
   return
  }
  let path=["Assemble PDF":"PDF Tools/Assemble.html","Format guide":"Guide.html"][name] ?? ((name.contains("Craft") ? "ArtCraft/" : "")+name+".app")
  if !NSWorkspace.shared.open(root.appendingPathComponent(path)){status.stringValue="Unable to open "+path+". Keep the bundle together."}
 }
}
let controller=Controller()
app.delegate=controller;app.setActivationPolicy(.regular)
let menu=NSMenu();let sub=NSMenu();let item=NSMenuItem();menu.addItem(item);item.submenu=sub
sub.addItem(withTitle:"Quit Productivity Studio",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
app.mainMenu=menu;app.run()
