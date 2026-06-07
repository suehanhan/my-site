import { NextResponse } from "next/server";
import { prisma } from "@/server/db";
import { getAuthedUser } from "@/server/auth/api";
import { nanoid } from "nanoid";
import path from "path";
import { mkdir, writeFile } from "fs/promises";
import { chatText } from "@/server/ai/client";

export const runtime = "nodejs";

// 内存缓存：questionId → AI 分析结果
const aiCache = new Map<string, { ok: boolean; reply?: string; error?: string }>();

export async function POST(req: Request) {
  const me = await getAuthedUser();
  if (!me) return NextResponse.json({ error: "未登录" }, { status: 401 });

  const form = await req.formData();
  const text = String(form.get("text") || "").trim();
  const file = form.get("image");
  const image = file instanceof File ? file : null;

  if (!text && !image) return NextResponse.json({ error: "请上传图片或输入文本" }, { status: 400 });

  let imageUrl: string | null = null;
  let imageDataUrl: string | undefined = undefined;

  if (image) {
    const buf = Buffer.from(await image.arrayBuffer());
    const ext = guessExt(image.type);
    const name = `${Date.now()}-${nanoid(6)}.${ext}`;
    const dir = path.join(process.cwd(), "public", "uploads");
    await mkdir(dir, { recursive: true });
    await writeFile(path.join(dir, name), buf);
    imageUrl = `/uploads/${name}`;
    imageDataUrl = `data:${image.type || "image/png"};base64,${buf.toString("base64")}`;
  }

  // 1) 立即保存题目
  const question = await prisma.question.create({
    data: {
      type: "solution",
      difficulty: "medium",
      content: text || (imageUrl ? "（图片题目）" : ""),
      answer: null,
      solution: null,
      pitfalls: null,
      knowledgePoints: [],
      source: "uploaded",
      imageUrl,
      status: "pending",
    },
    select: { id: true, status: true, content: true, imageUrl: true, createdAt: true },
  });

  // 2) 异步启动 AI 分析（不阻塞响应）
  analyzeInBackground(question.id, { text, imageDataUrl });

  // 3) 立即返回（前端轮询获取结果）
  return NextResponse.json({ question, aiStatus: "processing" });
}

async function analyzeInBackground(
  questionId: string,
  input: { text: string; imageDataUrl?: string },
) {
  const system = [
    "你是圆锥曲线教学专家。学生提交了一道圆锥曲线题目（文本或图片），请做以下三件事：",
    "1) 给出完整解答，逐步写出推导过程",
    "2) 标注易错点和关键考点",
    "3) 生成 3 道同考点、难度递进的变式题（基础→中等→困难），每道变式题也给出答案和解题思路",
    "",
    "请用中文回复，数学公式用 $...$ 或 $$...$$ 标记。",
  ].join("\n");

  const user = input.text
    ? `【学生提交的题目】\n${input.text}\n\n请按上述要求分析此题。`
    : "学生提交了一张题目图片，请识别并分析此题。";

  const result = await chatText({ system, user, imageDataUrl: input.imageDataUrl });
  aiCache.set(questionId, result);

  // 如果成功，把回复存入 DB
  if (result.ok) {
    await prisma.question.update({
      where: { id: questionId },
      data: { solution: result.reply },
    }).catch(() => {});
  }
}

// GET /api/questions/upload?id=xxx → 查询 AI 分析状态
export async function GET(req: Request) {
  const url = new URL(req.url);
  const id = url.searchParams.get("id");
  if (!id) return NextResponse.json({ error: "缺少 id 参数" }, { status: 400 });

  const cached = aiCache.get(id);
  if (!cached) return NextResponse.json({ aiStatus: "processing" });

  aiCache.delete(id);
  if (cached.ok) return NextResponse.json({ aiStatus: "done", aiAnalysis: cached.reply });
  return NextResponse.json({ aiStatus: "error", aiError: cached.error });
}

function guessExt(mime: string) {
  if (mime === "image/jpeg") return "jpg";
  if (mime === "image/webp") return "webp";
  if (mime === "image/gif") return "gif";
  return "png";
}
