package de.spozzfroin.amiga.datatool.config.sources;

import java.util.LinkedHashMap;

import de.spozzfroin.amiga.datatool.config.TargetFile;

public class SourceFactory {

	public Source create(TargetFile targetFile, LinkedHashMap<String, Object> parameter) {
		var filename = (String) parameter.get("filename");
		var extension = filename.substring(filename.lastIndexOf(".") + 1).toLowerCase();
		var source = this.createInstance(targetFile, extension);
		source.initFromConfig(parameter);
		return source;
	}

	private Source createInstance(TargetFile targetFile, String extension) {
		switch (extension) {
		case "asm":
			return new AsmSource(targetFile);
		case "iff":
			return new IffSource(targetFile);
		case "mod":
			return new ModSource(targetFile);
		case "wav":
			return new WavSource(targetFile);
		case "tmx":
			return new TiledSource(targetFile);
		case "svg":
			return new SvgPathSource(targetFile);
		case "bobtype":
			return new BobTypeSource(targetFile);
		case "enemytype":
			return new EnemyTypeSource(targetFile);
		case "png":
			return new PngSource(targetFile);
		case "enemybullet":
			return new EnemyBulletSource(targetFile);
		case "enemybulletdefinitionlist":
			return new EnemyBulletDefinitionListSource(targetFile);
		default:
			throw new RuntimeException("unknown extension: " + extension);
		}
	}
}
