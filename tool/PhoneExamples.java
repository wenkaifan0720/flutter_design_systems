import com.google.i18n.phonenumbers.AsYouTypeFormatter;
import com.google.i18n.phonenumbers.PhoneNumberUtil;
import com.google.i18n.phonenumbers.PhoneNumberUtil.PhoneNumberFormat;
import com.google.i18n.phonenumbers.PhoneNumberUtil.PhoneNumberType;
import com.google.i18n.phonenumbers.Phonenumber.PhoneNumber;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;

/**
 * Writes packages/ui_core/test/data/phone_numbers.txt: the example numbers of every country as libphonenumber writes
 * them digit by digit.
 *
 * <pre>java -cp libphonenumber-9.0.46.jar tool/PhoneExamples.java packages/ui_core/test/data/phone_numbers.txt</pre>
 */
public class PhoneExamples {
  public static void main(String[] args) throws Exception {
    PhoneNumberUtil util = PhoneNumberUtil.getInstance();
    List<String> lines = new ArrayList<>();
    for (String region : new TreeSet<>(util.getSupportedRegions())) {
      TreeSet<String> seen = new TreeSet<>();
      for (PhoneNumberType type : PhoneNumberType.values()) {
        PhoneNumber number = util.getExampleNumberForType(region, type);
        if (number == null || !region.equals(util.getRegionCodeForNumber(number))) continue;
        String whole = util.format(number, PhoneNumberFormat.E164);
        if (!seen.add(whole)) continue;
        String home = PhoneNumberUtil.normalizeDigitsOnly(util.format(number, PhoneNumberFormat.NATIONAL));
        lines.add(
            String.join(
                ";",
                region,
                whole,
                util.format(number, PhoneNumberFormat.INTERNATIONAL),
                typed(util.getAsYouTypeFormatter(region), whole),
                typed(util.getAsYouTypeFormatter(region), home)));
      }
    }
    Files.writeString(Path.of(args[0]), String.join("\n", lines) + "\n");
  }

  private static String typed(AsYouTypeFormatter formatter, String keys) {
    List<String> steps = new ArrayList<>();
    for (char key : keys.toCharArray()) steps.add(formatter.inputDigit(key));
    return String.join("|", steps);
  }
}
