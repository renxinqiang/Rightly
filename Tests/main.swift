// 验证新建文件命名和模板列表，不依赖 Finder。
import Foundation

var failures = 0
func check(_ ok: Bool, _ message: String) {
    print(ok ? "  ok   \(message)" : "  FAIL \(message)")
    if !ok { failures += 1 }
}

print("FileNaming")
let dir = URL(fileURLWithPath: "/tmp/x")
check(FileNaming.uniqueURL(in: dir, base: "未命名", ext: "txt") { _ in false }.lastPathComponent == "未命名.txt", "没有重名时用原名")
var taken: Set<String> = ["未命名.txt", "未命名 2.txt"]
check(FileNaming.uniqueURL(in: dir, base: "未命名", ext: "txt") { taken.contains($0.lastPathComponent) }.lastPathComponent == "未命名 3.txt", "重名时自动加序号")

print("FileTemplate")
check(Set(FileTemplate.all.map(\.id)).count == FileTemplate.all.count, "模板 id 不重复")
check(FileTemplate.defaultEnabled.allSatisfy { id in FileTemplate.all.contains { $0.id == id } }, "默认模板都存在")
check(FileTemplate.all.filter { $0.resource != nil }.map(\.id) == ["docx", "xlsx"], "Office 模板走打包文件")

print(failures == 0 ? "ALL PASSED" : "\(failures) FAILED")
exit(failures == 0 ? 0 : 1)
