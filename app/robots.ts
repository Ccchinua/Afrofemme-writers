import type {MetadataRoute} from "next";
export default function robots():MetadataRoute.Robots{
 const base=process.env.NEXT_PUBLIC_SITE_URL||"https://afrofemme-writers.vercel.app";
 return {rules:{userAgent:"*",allow:["/","/stories","/privacy","/terms","/community-guidelines"],disallow:["/admin","/auth","/community","/dashboard","/feed","/forgot-password","/inbox","/journey","/login","/member","/notifications","/profile","/reading-list","/reset-password","/signup"]},sitemap:base.replace(/\/$/,"")+"/sitemap.xml"};
}